----------------------------------------------------------------------------------
-- Time Configuration Module
----------------------------------------------------------------------------------

--  Libraries  -------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

----------------------------------------------------------------------------------
-- Description
----------------------------------------------------------------------------------
-- This module returns values of year, month and day defined by 5 push buttons
-- This 5 push buttons are the ones in nexys DDR4
-- BTNU = Up | BTND = Down | BTNL = Left | BTNR = Right | BTNC = Set
-- The problem is approached with an FSM
-- At the beggining, all values are zero
-- The values are adjusted by order: year1 -> year2 -> month -> day
-- year1 are the units of year (up/down by one)
-- year2 are the centuries of year (up/down by 100)
-- Right and Left buttons are used to select wich unit of time is to be adjusted
-- Up and Down incremets/decrements by 1 the previous value
-- Set button saves all values
-- After making Right or Left the value of the digit is saved
-- Done output is just a tick to inform that the configuration was finished
----------------------------------------------------------------------------------
-- 
----------------------------------------------------------------------------------

-- Entity  -----------------------------------------------------------------------
entity date_config is
    Port ( 
        clk : in STD_LOGIC;
        reset : in STD_LOGIC;
        start : in STD_LOGIC; -- ON/OFF button
        up, down, left, right, set : in STD_LOGIC; -- Push buttons
        year : out STD_LOGIC_VECTOR (15 downto 0);
        month, day : out STD_LOGIC_VECTOR (6 downto 0);
        week_day : out STD_LOGIC_VECTOR (2 downto 0);
        new_day : out STD_LOGIC;
        done : out STD_LOGIC
    );
end date_config;

--  Architecture  ----------------------------------------------------------------
architecture Behavioral of date_config is

-- Auxiliary signals
signal clk_count : unsigned (19 downto 0); -- To count the nº of clk cycles
signal mod_enable : std_logic; -- To enable mod operation
signal predict_day : std_logic; -- To enable day prediction


-- Leap year detector signals 
signal year_value : unsigned (15 downto 0);                         -- To store the value of the year
signal leap_year : std_logic;                                       -- Leap year condition
signal max_day : unsigned (6 downto 0);                             -- Maximum days of the month
signal ready_100, ready_400 : std_logic := '0';
signal A_100, A_400 : std_logic_vector (15 downto 0);               -- Dividends of mod modules
signal year_mod_100, year_mod_400 : std_logic_vector (15 downto 0); -- Outputs of mod modules
signal start_mod_100, start_mod_400 : std_logic;
signal done_mod_100, done_mod_400 : std_logic;
signal day_value : unsigned (6 downto 0);

-- Buttons signals
signal up_debounced, down_debounced, left_debounced, right_debounced, set_debounced : std_logic;
signal up_tick, down_tick, left_tick, right_tick, set_tick : std_logic;

-- Data signals
signal year1_reg, year2_reg, month_reg, day_reg : unsigned (6 downto 0) := (others => '0');
signal year1_next, year2_next, month_next, day_next : unsigned (6 downto 0) := (others => '0');

--State signals
type state_type is (idle, set_year1, set_year2, set_month, set_day, finish);
signal state_reg, state_next : state_type;

begin

    -----------------------------------------------------------------------------------------------
    -- Module instantiation
    -----------------------------------------------------------------------------------------------
    day_of_week: entity work.day_prediction
    port map (
        clk => clk,
        reset => reset,
        day => day,
        month => month,
        year => year,
        day_new => predict_day,
        is_leap => leap_year,
        week_day => week_day,
        done => new_day
    );
    -- Debouncing and edge_detect modules to use the real rising edge of the push buttons    
    debounce_up: entity work.debouncing
    port map (
        clk => clk,
        reset => reset,
        input => up,
        output => up_debounced
    );
    debounce_down: entity work.debouncing
    port map (
        clk => clk,
        reset => reset,
        input => down,
        output => down_debounced
    );
    debounce_left: entity work.debouncing
    port map (
        clk => clk,
        reset => reset,
        input => left,
        output => left_debounced
    );
    debounce_right: entity work.debouncing
    port map (
        clk => clk,
        reset => reset,
        input => right,
        output => right_debounced
    );
    debounce_set: entity work.debouncing
    port map (
        clk => clk,
        reset => reset,
        input => set,
        output => set_debounced
    );
    edge_detect_up: entity work.edge_detector
    port map (
        clk => clk,
        reset => reset,
        level => up_debounced,
        tick => up_tick
    );
    edge_detect_down: entity work.edge_detector
    port map (
        clk => clk,
        reset => reset,
        level => down_debounced,
        tick => down_tick
    );
    edge_detect_left: entity work.edge_detector
    port map (
        clk => clk,
        reset => reset,
        level => left_debounced,
        tick => left_tick
    );
    edge_detect_right: entity work.edge_detector
    port map (
        clk => clk,
        reset => reset,
        level => right_debounced,
        tick => right_tick
    );
    edge_detect_set: entity work.edge_detector
    port map (
        clk => clk,
        reset => reset,
        level => set_debounced,
        tick => set_tick
    );
    
    -- To perform operation year mod 100
    mod_100: entity work.mod_operation
    port map (
        clk => clk,
        reset => reset,
        start => mod_enable,
        A => A_100,
        B => std_logic_vector(to_unsigned(100,16)),
        result => year_mod_100,
        done => done_mod_100
    );
    
    -- To perform operation year mod 400
    mod_400: entity work.mod_operation
    port map (
        clk => clk,
        reset => reset,
        start => mod_enable,
        A => A_400,
        B => std_logic_vector(to_unsigned(400,16)),
        result => year_mod_400,
        done => done_mod_400
    );
    
    -- Process to generate mod_enable and predict_day every 10ms
    process (clk, reset)
    begin

        if (reset = '1') then

            clk_count <= (others => '0');
            mod_enable <= '0';
            predict_day <= '0';

        elsif (rising_edge(clk)) then

            if(clk_count = 999999) then -- Correct: 999999 | Put 9 for simulation

                mod_enable <= '1';
                predict_day <= '1';
                clk_count <= (others => '0');

            else

                clk_count <= clk_count + 1;
                mod_enable <= '0';
                predict_day <= '0';

            end if;

        end if;

    end process;
    
    -- Leap year detector
    process(clk, reset)
    begin
        if reset = '1' then

            leap_year <= '1'; -- Default to year 2000
        
        elsif rising_edge(clk) then
           
            if unsigned(year_mod_400) = 0 then -- If the year is multiple of 400
             
                leap_year <= '1';
            
            elsif unsigned(year_mod_100) = 0 then -- If the year is multiple of 100
            
                leap_year <= '0';
                
            elsif year_value (1 downto 0) = "00" then  -- If the year is multiple of 4
            
                leap_year <= '1';
            
            else
                
                leap_year <= '0';
                
            end if;
            
        end if;   
    
    end process;
    
    --  Max days of the month 
    process(month_reg, leap_year)
    begin
        case to_integer(month_reg) is
            when 1 | 3 | 5 | 7 | 8 | 10 | 12 =>
                max_day <= to_unsigned (31,7);
            when 4 | 6 | 9 | 11 =>
                max_day <= to_unsigned (30,7);
            when 2 =>
                if leap_year = '1' then
                    max_day <= to_unsigned (29,7);
                else
                    max_day <= to_unsigned (28,7);
                end if;
            when others =>
                max_day <= to_unsigned (31,7);
        end case;
    end process;
    
    -- Leap year correction
    process(leap_year, max_day, day_reg)
    begin
        if (leap_year = '0') and (day_reg >= max_day) then
            day_value <=  max_day;
        else
            day_value <= day_reg;
        end if;
    end process;
    
    -----------------------------------------------------------------------------------------------
    -- FSMD logic
    -----------------------------------------------------------------------------------------------
    
    -- State and Data registers behaviour
    process (clk, reset)
    begin
    
        if reset = '1' then
        
            -- Default state is idle
            state_reg <= idle;
            
            -- Reset all registers
            year1_reg <= to_unsigned(0,7);
            year2_reg <= to_unsigned(20,7);
            month_reg <= to_unsigned(1,7);
            day_reg <= to_unsigned(3,7);
            
        elsif (rising_edge (clk)) then
        
            -- FSM only works if the mode is ON
            if (start = '1') then    
                        
                -- On every clock cycle
                -- State goes to _next
                state_reg <= state_next;
                
                -- All registers take the _next value
                year1_reg <= year1_next;
                year2_reg <= year2_next;
                month_reg <= month_next;
                day_reg <= day_next;
                
            end if;
            
        end if;
        
    end process;

    -- State control (FSM and dataflow)
    process (state_reg, year1_reg, year2_reg, month_reg, day_reg,
            set_tick, up_tick, down_tick, left_tick, right_tick, year_value, max_day)
    begin
    
        -- Default tasks
        state_next <= state_reg;
        year1_next <= year1_reg;
        year2_next <= year2_reg;
        month_next <= month_reg;
        day_next <= day_reg;   
        done <= '0';
        start_mod_100 <= '0';
        start_mod_400 <= '0';
                
        -- Next state and data transitions
        case state_reg is
        
            when idle =>

                if (set_tick = '1') then
                
                    -- Resets values
                    year1_next <= to_unsigned(0,7);
                    year2_next <= to_unsigned(20,7);
                    month_next <= to_unsigned(1,7);
                    day_next <= to_unsigned(3,7);
                  
                    state_next <= set_year1;
                    
                end if;
                
            when set_year1 =>
            
                -- Here we increment/decrement year1_reg with up/down
                -- The order of if then else is important to define priorites in case many buttons are pressed simultaneously
                if (up_tick = '1') then
                    
                    -- If year1_reg is already 99 we cant increment more. Reset to 1
                    if (year1_reg >= 99) then
                        year1_next <= (others => '0');
                    else
                        year1_next <= year1_reg + 1;
                    end if;
                    
                elsif (down_tick = '1') then
                
                    -- If year1_reg is already 1 we cant decrement more. Go back to 99
                    if (year1_reg = 0) then
                        year1_next <= to_unsigned(99,7);
                    else
                        year1_next <= year1_reg - 1;
                    end if;
                
                -- Or we change to another state with left/right/set
                elsif (left_tick = '1') then
                    -- Moves forward to year2 config
                    state_next <= set_year2; 
                    
                elsif (right_tick = '1') then
                    -- Moves to day config (end of the loop)
                    state_next <= set_day;
                    
                elsif (set_tick = '1') then
                    -- Moves to finish configuration
                    state_next <= finish;
                       
                end if;

             when set_year2 =>
            
                -- Here we increment/decrement year2_reg with up/down
                -- The order of if then else is important to define priorites in case many buttons are pressed simultaneously
                if (up_tick = '1') then
                
                    -- If year2_reg is already 99 we cant increment more. Reset to zero
                    if (year2_reg >= 99) then
                        year2_next <= (others => '0');
                    else
                        year2_next <= year2_reg + 1;
                    end if;
                    
                elsif (down_tick = '1') then
                
                    -- If year2_reg is already 0 we cant decrement more. Go back to 99
                    if (year2_reg = 0) then
                        year2_next <= to_unsigned(99,7);
                    else
                        year2_next <= year2_reg - 1;
                    end if;
                    
                -- Or we change to another state with left/right/set
                elsif (left_tick = '1') then
                    -- Moves forward to month config
                    state_next <= set_month; 
                    
                    -- Start mod operation modules after adjusting the year
                    start_mod_100 <= '1';
                    start_mod_400 <= '1';
                    
                elsif (right_tick = '1') then
                    -- Moves back to year1 config
                    state_next <= set_year1; 
                     
                elsif (set_tick = '1') then
                    -- Moves to finish configuration
                    state_next <= finish;
                     
                end if;
                
            when set_month =>
            
                -- Here we increment/decrement month_reg with up/down
                -- The order of if then else is important to define priorites in case many buttons are pressed simultaneously
                if (up_tick = '1') then
                
                    -- If month_reg is already 12 we cant increment more. Reset to 1
                    if (month_reg >= 12) then
                        month_next <= to_unsigned(1,7);
                    else
                        month_next <= month_reg + 1;
                    end if;
                    
                elsif (down_tick = '1') then
                
                    -- If month_reg is already 1 we cant decrement more. Go back to 12
                    if (month_reg = 1) then
                        month_next <= to_unsigned(12,7);
                    else
                        month_next <= month_reg - 1;
                    end if;
                    
                -- Or we change to another state with left/right/set
                elsif (left_tick = '1') then
                    -- Moves forward to day config
                    state_next <= set_day; 
                    
                elsif (right_tick = '1') then
                    -- Moves back to year2 config
                    state_next <= set_year2;
                      
                elsif (set_tick = '1') then
                    -- Moves to finish configuration
                    state_next <= finish;
                     
                end if;
                
            when set_day =>
            
                -- Here we increment/decrement day_reg with up/down
                -- The order of if then else is important to define priorites in case many buttons are pressed simultaneously
                if (up_tick = '1') then
                
                    -- If day_reg is already max_day we cant increment more. Reset to 1
                    if (day_reg >= max_day) then
                        day_next <= to_unsigned(1,7);
                    else
                        day_next <= day_reg + 1;
                    end if;
                    
                elsif (down_tick = '1') then
                
                    -- If day_reg is already 1 we cant decrement more. Go back to max_day
                    if (day_reg = 1) then
                        day_next <= max_day;
                    else
                        day_next <= day_reg - 1;
                    end if;
                    
                -- Or we change to another state with left/right/set
                elsif (left_tick = '1') then
                    -- Moves back to centiyear2ond config
                    state_next <= set_year1; 
                    
                elsif (right_tick = '1') then
                    -- Moves back to month config
                    state_next <= set_month;  
                    
                elsif (set_tick = '1') then
                    -- Moves to finish configuration
                    state_next <= finish;
                     
                end if;         
        
            when finish =>
                -- Informs configuration is done
                done <= '1';
                state_next <= idle; 
                
        end case;
    end process;

-- Since year2 is the century we multiply by 100 and sum year1
-- Resize needed to ensure 16bit width
year_value <= resize(year2_reg * 100 + year1_reg, 16);

-- To the modulo operation module
A_100 <= std_logic_vector(year_value);
A_400 <= std_logic_vector(year_value);

-- Outputs
year <= std_logic_vector (year_value); 
month  <= std_logic_vector(month_reg); 
day <= std_logic_vector (day_value); 

end Behavioral;


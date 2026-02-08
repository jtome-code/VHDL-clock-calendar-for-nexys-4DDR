----------------------------------------------------------------------------------
-- Stop Watch Module
----------------------------------------------------------------------------------

-- This module is a stop watch -- when the set button is pressed it stops
-- When it is pressed a second time it resets

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity stop_watch is
    Port ( 
        clk : in STD_LOGIC;
        reset : in STD_LOGIC;
        start : in STD_LOGIC; -- To turn the stop watch ON/OFF
        set, restart : in STD_LOGIC; -- Push button
        csec : out STD_LOGIC_VECTOR (6 downto 0); -- Output cseconds value: 0-99 (7bits needed, 7 used for simplicity)
        sec : out STD_LOGIC_VECTOR (6 downto 0); -- Output seconds value: 0-60 (6bits needed, 7 used for simplicity)
        min : out STD_LOGIC_VECTOR (6 downto 0); -- Output minutes value: 0-60 (6bits needed, 7 used for simplicity)
        hour : out STD_LOGIC_VECTOR (6 downto 0); -- Output hour value: 0-24 (5bits needed, 7 used for simplicity)
    );
end stop_watch;

architecture Behavioral of stop_watch is

signal csec_enable : std_logic;
signal set_debounced, set_tick : std_logic;
signal restart_debounced, restart_tick : std_logic;
signal start_clock : std_logic; -- Start the module
signal clock_new_vals : std_logic;
signal csec_ini, sec_ini, min_ini, hour_ini : std_logic_vector (6 downto 0) := (others => '0');
signal day_ini, month_ini  : std_logic_vector(6 downto 0) := (others => '0'); -- Clock module initial values
signal year_ini  : std_logic_vector(15 downto 0) := (others => '0'); -- Clock module initial values
signal csec_clock, sec_clock, min_clock, hour_clock : std_logic_vector (6 downto 0) := (others => '0');
signal day_clock, month_clock   : std_logic_vector(6 downto 0); -- Outputs of clock module
signal year_clock  : std_logic_vector(15 downto 0); -- Outputs of clock module
signal csec_reg, sec_reg, min_reg, hour_reg : std_logic_vector (6 downto 0);  -- Register for time values
signal csec_next, sec_next, min_next, hour_next : std_logic_vector (6 downto 0);  -- Register for next time values
type state_type is (idle, count, stop_count);
signal state_reg, state_next : state_type;

begin

    -----------------------------------------------------------------------------------------------
    -- Module instantiation
    -----------------------------------------------------------------------------------------------
    debounce_set: entity work.debouncing
    port map (
        clk => clk,
        reset => reset,
        input => set,
        output => set_debounced
    );
    
    edge_detect_set: entity work.edge_detector
    port map (
        clk => clk,
        reset => reset,
        level => set_debounced,
        tick => set_tick
    );
    
    debounce_restart: entity work.debouncing
    port map (
        clk => clk,
        reset => reset,
        input => restart,
        output => restart_debounced
    );
    
    edge_detect_restart: entity work.edge_detector
    port map (
        clk => clk,
        reset => reset,
        level => restart_debounced,
        tick => restart_tick
    );
    
    clock: entity work.clock
    port map (
        -- Inputs
        clk => clk,
        reset => reset,
        start => start_clock,
        ini_new => clock_new_vals,
        csec_ini => csec_ini, sec_ini => sec_ini, min_ini => min_ini, hour_ini => hour_ini,
        day_ini => day_ini, month_ini => month_ini, year_ini => year_ini,
        -- Outputs
        csec => csec_clock, sec => sec_clock, min => min_clock, hour => hour_clock,
        day => day_clock, month => month_clock, year => year_clock
    );
    
    -----------------------------------------------------------------------------------------------
    -- Master FSM
    -----------------------------------------------------------------------------------------------
    -- State behaviour
    process (clk, reset)
    begin
    
        if reset = '1' then
        
            -- Default state is idle
            state_reg <= idle;
            
            -- Reset all registers
            csec_reg <= (others => '0');
            sec_reg <= (others => '0');
            min_reg <= (others => '0');
            hour_reg <= (others => '0');
            
        elsif (rising_edge (clk)) then
        
            -- On every clock cycle
            -- State goes to _next
            state_reg <= state_next;
            csec_reg <= csec_next;
            sec_reg <= sec_next;
            min_reg <= min_next;
            hour_reg <= hour_next;
            
        end if;
        
    end process;
    
    -- State transitions
    process (state_reg, set_tick, 
         csec_clock, sec_clock, min_clock, hour_clock, 
         csec_reg, sec_reg, min_reg, hour_reg)
    begin
    
        -- Default set
        state_next <= state_reg;
        start_clock <= '0';
        clock_new_vals <= '0';
        
        csec_next <= csec_reg;
        sec_next  <= sec_reg;
        min_next  <= min_reg;
        hour_next <= hour_reg;
    
        -- Forcing initial values to zero
        csec_ini <= (others => '0');
        sec_ini  <= (others => '0');
        min_ini  <= (others => '0');
        hour_ini <= (others => '0');
    
        case state_reg is
        
            when idle =>
                
                csec_next <= (others => '0');
                sec_next  <= (others => '0');
                min_next  <= (others => '0');
                hour_next <= (others => '0');
                clock_new_vals <= '1';
                
                if (start = '1' and set_tick = '1') then
                    state_next <= count;
                end if; 
                
            when count =>
            
                start_clock <= '1';
                
                -- Sends clock digits
                csec_next <= csec_clock;
                sec_next  <= sec_clock;
                min_next  <= min_clock;
                hour_next <= hour_clock;
                                    
                if set_tick = '1' then
                    state_next <= stop_count;
                end if;
            
            when stop_count =>
            
                start_clock <= '0';
                
                -- If set button is pressed again, goes to count again
                if (set_tick = '1') then
                    state_next <= count;
                -- If reset button is pressed, goes to count idle
                elsif (restart_tick = '1') then
                    state_next <= idle;
                end if; 
                       
        end case;
        
    end process;

csec <= csec_reg; 
sec  <= sec_reg;  
min  <= min_reg; 
hour <= hour_reg; 

end Behavioral;

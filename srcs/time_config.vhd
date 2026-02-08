----------------------------------------------------------------------------------
-- Time Configuration Module
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- This module returns values of csec, sec, min and hour defined by 5 push buttons
-- This 5 push buttons are the ones in nexys DDR4
-- BTNU = Up | BTND = Down | BTNL = Left | BTNR = Right | BTNC = Set
-- The problem is approached with an FSM
-- At the beggining, all values are zero
-- The values are adjusted by order: csec -> sec -> min -> hour
-- Right and Left buttons are used to select wich unit of time is to be adjusted
-- Up and Down incremets/decrements by 1 the previous value
-- Set button saves all values
-- After making Right or Left the value of the digit is saved
-- Example: Configuring 12:24:00:00 => we have to make left 2 times, then up 24 times, left again, up 12 times and Set
-- Done output is just a tick to inform that the configuration was finished

entity time_config is
    Port (
        clk : in STD_LOGIC;
        reset : in STD_LOGIC;
        start : in STD_LOGIC; -- ON/OFF button
        up, down, left, right, set : in STD_LOGIC; -- Push buttons
        csec_ini, sec_ini, min_ini, hour_ini : in STD_LOGIC_VECTOR (6 downto 0); 
        csec, sec, min, hour : out STD_LOGIC_VECTOR (6 downto 0);
        done : out STD_LOGIC
    );
end time_config;

architecture Behavioral of time_config is

signal csec_reg, sec_reg, min_reg, hour_reg : unsigned (6 downto 0) := (others => '0');
signal csec_next, sec_next, min_next, hour_next : unsigned (6 downto 0) := (others => '0');
signal up_debounced, down_debounced, left_debounced, right_debounced, set_debounced : std_logic;
signal up_tick, down_tick, left_tick, right_tick, set_tick : std_logic;
type state_type is (idle, set_csec, set_sec, set_min, set_hour, finish);
signal state_reg, state_next : state_type;

begin

    -----------------------------------------------------------------------------------------------
    -- Module instantiation
    -----------------------------------------------------------------------------------------------

    -- Debouncing and edge_detect modules used to use only the real rising edge of the push buttons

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
            csec_reg <= (others => '0');
            sec_reg <= (others => '0');
            min_reg <= (others => '0');
            hour_reg <= (others => '0');
        elsif (rising_edge (clk)) then
            -- FSM only works if the mode is ON
            if (start = '1') then
                -- On every clock cycle
                -- State goes to _next
                state_reg <= state_next;
                -- All registers take the _next value
                csec_reg <= csec_next;
                sec_reg <= sec_next;
                min_reg <= min_next;
                hour_reg <= hour_next;
            end if;
        end if;
    end process;

    -- State control (FSM and dataflow)
    process (
        state_reg,
        csec_reg, sec_reg, min_reg, hour_reg,
        set_tick, up_tick, down_tick, left_tick, right_tick
    )

    begin
        -- Default tasks
        state_next <= state_reg;
        csec_next <= csec_reg;
        sec_next <= sec_reg;
        min_next <= min_reg;
        hour_next <= hour_reg;
        done <= '0';
        -- Next state and data transitions
        case state_reg is
            when idle =>
            
            if (set_tick = '1') then
                    -- Resets values
                    csec_next <= unsigned (sec_ini);
                    sec_next <= unsigned (sec_ini);
                    min_next <= unsigned (min_ini);
                    hour_next <= unsigned (hour_ini);
                    state_next <= set_csec;
            end if;
            
            when set_csec =>

                -- Here we increment/decrement csec_reg with up/down
                -- The order of if then else is important to define priorites in case many buttons are pressed simultaneously
                if (up_tick = '1') then

                    -- If csec_reg is already 99 we cant increment more. Reset to zero
                    if (csec_reg = 99) then
                        csec_next <= (others => '0');
                    else
                        csec_next <= csec_reg + 1;
                    end if;

                elsif (down_tick = '1') then

                    -- If csec_reg is already 0 we cant decrement more. Go back to 99
                    if (csec_reg = 0) then
                        csec_next <= to_unsigned(99,7);
                    else
                        csec_next <= csec_reg - 1;
                    end if;

                -- Or we change to another state with left/right/set
                elsif (left_tick = '1') then
                    -- Moves forward to second config
                    state_next <= set_sec;

                elsif (right_tick = '1') then
                    -- Moves to hour config (end of the loop)
                    state_next <= set_hour;

                elsif (set_tick = '1') then
                    -- Moves to finish configuration
                    state_next <= finish;

                end if;

             when set_sec =>

                -- Here we increment/decrement sec_reg with up/down
                -- The order of if then else is important to define priorites in case many buttons are pressed simultaneously
                if (up_tick = '1') then

                    -- If sec_reg is already 59 we cant increment more. Reset to zero
                    if (sec_reg = 59) then
                        sec_next <= (others => '0');
                    else
                        sec_next <= sec_reg + 1;
                    end if;

                elsif (down_tick = '1') then

                    -- If sec_reg is already 0 we cant decrement more. Go back to 59
                    if (sec_reg = 0) then
                        sec_next <= to_unsigned(59,7);
                    else
                        sec_next <= sec_reg - 1;
                    end if;

                -- Or we change to another state with left/right/set
                elsif (left_tick = '1') then
                    -- Moves forward to minute config
                    state_next <= set_min;

                elsif (right_tick = '1') then
                    -- Moves back to csec config
                    state_next <= set_csec;

                elsif (set_tick = '1') then
                    -- Moves to finish configuration
                    state_next <= finish;

                end if;

            when set_min =>

                -- Here we increment/decrement min_reg with up/down
                -- The order of if then else is important to define priorites in case many buttons are pressed simultaneously
                if (up_tick = '1') then

                    -- If min_reg is already 59 we cant increment more. Reset to zero
                    if (min_reg = 59) then
                        min_next <= (others => '0');
                    else
                        min_next <= min_reg + 1;
                    end if;

                elsif (down_tick = '1') then

                    -- If min_reg is already 0 we cant decrement more. Go back to 59
                    if (min_reg = 0) then
                        min_next <= to_unsigned(59,7);
                    else
                        min_next <= min_reg - 1;
                    end if;

                -- Or we change to another state with left/right/set
                elsif (left_tick = '1') then
                    -- Moves forward to hour config
                    state_next <= set_hour;

                elsif (right_tick = '1') then
                    -- Moves back to sec config
                    state_next <= set_sec;

                elsif (set_tick = '1') then
                    -- Moves to finish configuration
                    state_next <= finish;

                end if;

            when set_hour =>

                -- Here we increment/decrement hour_reg with up/down
                -- The order of if then else is important to define priorites in case many buttons are pressed simultaneously
                if (up_tick = '1') then

                    -- If hour_reg is already 23 we cant increment more. Reset to zero
                    if (hour_reg = 23) then
                        hour_next <= (others => '0');
                    else
                        hour_next <= hour_reg + 1;
                    end if;

                elsif (down_tick = '1') then

                    -- If hour_reg is already 0 we cant decrement more. Go back to 23
                    if (hour_reg = 0) then
                        hour_next <= to_unsigned(23,7);
                    else
                        hour_next <= hour_reg - 1;
                    end if;

                -- Or we change to another state with left/right/set
                elsif (left_tick = '1') then
                    -- Moves back to centisecond config
                    state_next <= set_csec;

                elsif (right_tick = '1') then
                    -- Moves back to min config
                    state_next <= set_min;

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

csec <= std_logic_vector(csec_reg);
sec  <= std_logic_vector(sec_reg);
min  <= std_logic_vector(min_reg);
hour <= std_logic_vector(hour_reg);

end Behavioral;


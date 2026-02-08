----------------------------------------------------------------------------------
-- Full Timer Module
----------------------------------------------------------------------------------

-- This module is the integration of timer and time_config modules
-- When this module is activated, it enters configuration mode
-- The initial values of the timer are defined with push buttons
-- When set button is pressed the timer starts
-- When in ends, if the set button is pressed again, it goes to the config mode again

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity timer_complete is
    Port (
        clk : in STD_LOGIC;
        reset : in STD_LOGIC;
        start : in STD_LOGIC; -- To start the timer
        up, down, left, right, set : in STD_LOGIC; -- Push buttons
        csec : out STD_LOGIC_VECTOR (6 downto 0); -- Output cseconds value: 0-99 (7bits needed, 7 used for simplicity)
        sec : out STD_LOGIC_VECTOR (6 downto 0); -- Output seconds value: 0-60 (6bits needed, 7 used for simplicity)
        min : out STD_LOGIC_VECTOR (6 downto 0); -- Output minutes value: 0-60 (6bits needed, 7 used for simplicity)
        hour : out STD_LOGIC_VECTOR (6 downto 0); -- Output hour value: 0-24 (5bits needed, 7 used for simplicity)
        done : out STD_LOGIC -- To inform the timer finished
    );
end timer_complete;

architecture Behavioral of timer_complete is

signal csec_ini, sec_ini, min_ini, hour_ini : std_logic_vector (6 downto 0) := (others => '0');
signal csec_reg, sec_reg, min_reg, hour_reg : std_logic_vector (6 downto 0);  -- Register for time values
signal csec_next, sec_next, min_next, hour_next : std_logic_vector (6 downto 0);  -- Register for next time values
signal set_debounced, set_tick : std_logic;
signal start_config, start_timer : std_logic; -- Start the modules
signal csec_timer, sec_timer, min_timer, hour_timer : std_logic_vector (6 downto 0); -- Outputs of timer module
signal csec_ini_config, sec_ini_config, min_ini_config, hour_ini_config : std_logic_vector (6 downto 0); -- Inputs of config module
signal csec_config, sec_config, min_config, hour_config : std_logic_vector (6 downto 0); -- Outputs of config module
signal done_config, done_timer : std_logic; -- Done outputs of both modules
type state_type is (idle, config, count);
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

    -- Timer Mode
    timer: entity work.timer
    port map (
        clk => clk,
        reset => reset,
        start => start_timer,
        csec_ini => csec_ini,
        sec_ini => sec_ini,
        min_ini => min_ini,
        hour_ini => hour_ini,
        csec => csec_timer,
        sec => sec_timer,
        min => min_timer,
        hour => hour_timer,
        done => done_timer
    );

    -- Configuration Mode
    timer_config : entity work.time_config_timer
    port map (
        clk => clk,
        reset => reset,
        start => start_config,
        up => up,
        down => down,
        left => left,
        right => right,
        set => set,
        csec => csec_config,
        sec => sec_config,
        min => min_config,
        hour => hour_config,
        done => done_config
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
    process (state_reg, start, done_config, done_timer, set_tick,
         csec_config, sec_config, min_config, hour_config,
         csec_timer, sec_timer, min_timer, hour_timer,
         csec_reg, sec_reg, min_reg, hour_reg)
    begin

        -- Default tasks
        state_next <= state_reg;
        csec_next <= csec_reg;
        sec_next  <= sec_reg;
        min_next  <= min_reg;
        hour_next <= hour_reg;
        start_config <= '0';
        start_timer  <= '0';
        done <= '0';
        -- Next state and data transitions
        case state_reg is

            when idle =>
                -- All registers to 0
                csec_next <= (others => '0');
                sec_next <= (others => '0');
                min_next <= (others => '0');
                hour_next <= (others => '0');
                if (set_tick = '1') then
                    state_next <= config;
                end if;

            when config =>
                -- Starts config module
                start_config <= '1';
                
                -- Sends initial values to config module
                csec_ini_config <= (others => '0');
                sec_ini_config  <= (others => '0');
                min_ini_config  <= (others => '0');
                hour_ini_config <= (others => '0'); 
                
                -- Sends config digits to displays
                csec_next <= csec_config;
                sec_next <= sec_config;
                min_next <= min_config;
                hour_next <= hour_config;

                if done_config = '1' then
                    state_next <= count;
                end if;

            when count =>
                -- Start timer module
                start_timer <= '1';
                -- Sends timer digits to displays
                csec_next <= csec_timer;
                sec_next <= sec_timer;
                min_next <= min_timer;
                hour_next <= hour_timer;

                -- Timer resets if set button is pressed
                -- Or if it is completed
                if done_timer = '1' or set_tick = '1' then
                    state_next <= idle;
                    done <= '1';
                end if;

        end case;
    end process;

csec_ini <= csec_config;
sec_ini <= sec_config;
min_ini <= min_config;
hour_ini <= hour_config;

csec <= csec_reg;
sec  <= sec_reg;
min  <= min_reg;
hour <= hour_reg;

end Behavioral;

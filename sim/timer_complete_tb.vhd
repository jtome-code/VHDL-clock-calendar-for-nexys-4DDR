library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity timer_complete_tb is
-- Testbench has no ports
end timer_complete_tb;

architecture Behavioral of timer_complete_tb is

    -- Component Declaration
    component timer_complete
        Port (
            clk, reset, start : in STD_LOGIC;
            up, down, left, right, set : in STD_LOGIC;
            csec, sec, min, hour : out STD_LOGIC_VECTOR (6 downto 0);
            done : out STD_LOGIC
        );
    end component;

    -- Signals
    signal clk : std_logic := '0';
    signal reset : std_logic := '0';
    signal start : std_logic := '0';
    signal up, down, left, right, set : std_logic := '0';
    signal csec, sec, min, hour : std_logic_vector(6 downto 0);
    signal done : std_logic;

    constant clk_period : time := 10 ns;

begin

    -- Instantiate UUT
    uut: timer_complete port map (
        clk => clk, reset => reset, start => start,
        up => up, down => down, left => left, right => right, set => set,
        csec => csec, sec => sec, min => min, hour => hour,
        done => done
    );

    -- Clock Generation
    clk_process : process
    begin
        clk <= '0'; wait for clk_period/2;
        clk <= '1'; wait for clk_period/2;
    end process;

    -- Stimulus Process
    stim_proc: process
    begin
        -- 1. Initialize System
        reset <= '1';
        wait for 100 ns;
        reset <= '0';
        wait for 100 ns;

        -- 2. Enter Configuration Mode
        -- Setting 'start' high should move the FSM to 'config' state
        start <= '1';
        wait for 100 ns;

        -- 3. Simulate Button Presses (Configuring 1 second)
        -- Start configuration
        set <= '1'; wait for 20 ns; set <= '0';
        wait for 100 ns;

        -- Goes to sec config
        left <= '1'; wait for 20 ns; left <= '0';
        wait for 100 ns;

        -- Increment seconds once
        up <= '1'; wait for 20 ns; up <= '0';
        wait for 100 ns;

        -- Goes to min config
        left <= '1'; wait for 20 ns; left <= '0';
        wait for 100 ns;

        -- Increment mins once
        up <= '1'; wait for 20 ns; up <= '0';
        wait for 100 ns;

        -- 4. Press SET to start timer
        -- This should move FSM from 'config' to 'count'
        set <= '1'; wait for 20 ns; set <= '0';
        wait for 100 ns;

        -- 5. Observation Period
        wait until done = '1';

        report "Simulation Finished: Timer reached zero.";
        wait;
    end process;

end Behavioral;

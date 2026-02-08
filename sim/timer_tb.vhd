library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity timer_tb is
-- Testbench has no ports
end timer_tb;

architecture Behavioral of timer_tb is

    -- Component Declaration for the Unit Under Test (UUT)
    component timer
        Port (
            clk : in STD_LOGIC;
            reset : in STD_LOGIC;
            start : in STD_LOGIC;
            csec_ini, sec_ini, min_ini, hour_ini : in STD_LOGIC_VECTOR (6 downto 0);
            csec, sec, min, hour : out STD_LOGIC_VECTOR (6 downto 0);
            csec_new, sec_new, min_new, hour_new : out STD_LOGIC;
            done : out STD_LOGIC
        );
    end component;

    -- Signal declarations
    signal clk : std_logic := '0';
    signal reset : std_logic := '0';
    signal start : std_logic := '0';
    signal csec_ini : std_logic_vector(6 downto 0) := (others => '0');
    signal sec_ini : std_logic_vector(6 downto 0) := (others => '0');
    signal min_ini : std_logic_vector(6 downto 0) := (others => '0');
    signal hour_ini : std_logic_vector(6 downto 0) := (others => '0');

    signal csec, sec, min, hour : std_logic_vector(6 downto 0);
    signal csec_new, sec_new, min_new, hour_new : std_logic;
    signal done : std_logic;

    -- Clock period definition (100MHz clock)
    constant clk_period : time := 10 ns;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut: timer port map (
        clk => clk,
        reset => reset,
        start => start,
        csec_ini => csec_ini,
        sec_ini => sec_ini,
        min_ini => min_ini,
        hour_ini => hour_ini,
        csec => csec,
        sec => sec,
        min => min,
        hour => hour,
        csec_new => csec_new,
        sec_new => sec_new,
        min_new => min_new,
        hour_new => hour_new,
        done => done
    );

    -- Clock process definitions
    clk_process : process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        -- 1. Global Reset
        reset <= '1';
        wait for 50 ns;
        reset <= '0';
        wait for 50 ns;

        -- 2. Configuration Mode (start = '0')
        -- Set timer to 1 minute and 2 seconds for testing cascade
        min_ini  <= std_logic_vector(to_unsigned(1, 7));
        sec_ini  <= std_logic_vector(to_unsigned(2, 7));
        csec_ini <= std_logic_vector(to_unsigned(0, 7));
        start <= '0';
        wait for 100 ns;

        -- 3. Start Counting (start = '1')
        start <= '1';

        -- Wait until the first second passes
        wait until sec_new = '1';
        report "First second decremented";

        -- Wait until the second second passes (should trigger minute decrement)
        wait until sec_new = '1';
        report "Minute should be decrementing now!";

        -- 4. Check for Finish
        wait until done = '1';
        report "Timer finished successfully";

        -- End simulation
        wait;
    end process;

end Behavioral;

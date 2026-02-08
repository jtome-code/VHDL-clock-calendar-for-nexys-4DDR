library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity time_config_tb is
-- Testbench has no ports
end time_config_tb;

architecture Behavioral of time_config_tb is

    -- Component Declaration
    component time_config
        Port (
            clk      : in  STD_LOGIC;
            reset    : in  STD_LOGIC;
            start    : in  STD_LOGIC; -- Module activation
            up       : in  STD_LOGIC;
            down     : in  STD_LOGIC;
            left     : in  STD_LOGIC;
            right    : in  STD_LOGIC;
            set      : in  STD_LOGIC;
            csec     : out STD_LOGIC_VECTOR (6 downto 0);
            sec      : out STD_LOGIC_VECTOR (6 downto 0);
            min      : out STD_LOGIC_VECTOR (6 downto 0);
            hour     : out STD_LOGIC_VECTOR (6 downto 0);
            csec_new : out STD_LOGIC;
            sec_new  : out STD_LOGIC;
            min_new  : out STD_LOGIC;
            hour_new : out STD_LOGIC;
            done     : out STD_LOGIC -- Signal indicating configuration is finished
        );
    end component;

    -- Signal declarations
    signal clk      : std_logic := '0';
    signal reset    : std_logic := '0';
    signal start    : std_logic := '0';
    signal up       : std_logic := '0';
    signal down     : std_logic := '0';
    signal left     : std_logic := '0';
    signal right    : std_logic := '0';
    signal set      : std_logic := '0';

    signal csec, sec, min, hour : std_logic_vector(6 downto 0);
    signal csec_new, sec_new, min_new, hour_new, done : std_logic;

    -- Clock period definition
    constant clk_period : time := 10 ns;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut: time_config port map (
        clk => clk, reset => reset, start => start,
        up => up, down => down, left => left, right => right, set => set,
        csec => csec, sec => sec, min => min, hour => hour,
        csec_new => csec_new, sec_new => sec_new,
        min_new => min_new, hour_new => hour_new, done => done
    );

    -- Clock process
    clk_process : process
    begin
        clk <= '0'; wait for clk_period/2;
        clk <= '1'; wait for clk_period/2;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        -- 1. Initial Reset
        reset <= '1';
        wait for 50 ns;
        reset <= '0';
        wait for 50 ns;

        -- 2. Activate Module
        start <= '1';
        wait for 50 ns;

        -- 3. Testing Increment (Seconds)

        -- Start configuration
        set <= '1'; wait for 20 ns; set <= '0';
        wait for 100 ns;

        -- We pulse 'right' twice
        right <= '1'; wait for 20 ns; right <= '0';
        wait for 40 ns;
        right <= '1'; wait for 20 ns; right <= '0';
        wait for 40 ns;

        -- Pulse 'up' 3 times to set 3 seconds
        up <= '1'; wait for 20 ns; up <= '0'; wait for 40 ns;
        up <= '1'; wait for 20 ns; up <= '0'; wait for 40 ns;
        up <= '1'; wait for 20 ns; up <= '0'; wait for 40 ns;

        -- 4. Testing Decrement (Minutes)
        -- Move cursor back 'left'
        left <= '1'; wait for 20 ns; left <= '0';
        wait for 40 ns;

        -- Pulse 'up' twice to set 2 minutes
        up <= '1'; wait for 20 ns; up <= '0'; wait for 40 ns;
        up <= '1'; wait for 20 ns; up <= '0'; wait for 40 ns;

        -- Pulse 'down' once to result in 1 minute
        down <= '1'; wait for 20 ns; down <= '0';
        wait for 100 ns;

        -- 5. Finalize Configuration
        -- Pressing 'set' should trigger 'done' output
        set <= '1'; wait for 20 ns; set <= '0';

        wait for 200 ns;

        -- Check if start = '0' disables updates
        start <= '0';
        up <= '1'; wait for 20 ns; up <= '0';

        wait;
    end process;

end Behavioral;

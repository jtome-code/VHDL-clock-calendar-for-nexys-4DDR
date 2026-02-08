----------------------------------------------------------------------------------
-- Testbench for Clock Module
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity clock_tb is
-- Testbench has no ports
end clock_tb;

architecture sim of clock_tb is

    -- Component Declaration
    component clock
        Port ( 
            clk       : in STD_LOGIC;
            reset     : in STD_LOGIC;
            start     : in STD_LOGIC;
            ini_new   : in STD_LOGIC;
            csec_ini  : in STD_LOGIC_VECTOR (6 downto 0);
            sec_ini   : in STD_LOGIC_VECTOR (6 downto 0);
            min_ini   : in STD_LOGIC_VECTOR (6 downto 0);
            hour_ini  : in STD_LOGIC_VECTOR (6 downto 0);
            day_ini   : in STD_LOGIC_VECTOR (6 downto 0);
            month_ini : in STD_LOGIC_VECTOR (6 downto 0);
            year_ini  : in STD_LOGIC_VECTOR (15 downto 0);
            csec      : out STD_LOGIC_VECTOR (6 downto 0);
            sec       : out STD_LOGIC_VECTOR (6 downto 0);
            min       : out STD_LOGIC_VECTOR (6 downto 0);
            hour      : out STD_LOGIC_VECTOR (6 downto 0);
            day       : out STD_LOGIC_VECTOR (6 downto 0);
            month     : out STD_LOGIC_VECTOR (6 downto 0);
            year      : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    -- Signals to connect to UUT (Unit Under Test)
    signal clk       : std_logic := '0';
    signal reset     : std_logic := '0';
    signal start     : std_logic := '0';
    signal ini_new   : std_logic := '0';
    signal csec_ini  : std_logic_vector(6 downto 0) := (others => '0');
    signal sec_ini   : std_logic_vector(6 downto 0) := (others => '0');
    signal min_ini   : std_logic_vector(6 downto 0) := (others => '0');
    signal hour_ini  : std_logic_vector(6 downto 0) := (others => '0');
    signal day_ini   : std_logic_vector(6 downto 0) := (others => '0');
    signal month_ini : std_logic_vector(6 downto 0) := (others => '0');
    signal year_ini  : std_logic_vector(15 downto 0) := (others => '0');

    signal csec_out  : std_logic_vector(6 downto 0);
    signal sec_out   : std_logic_vector(6 downto 0);
    signal min_out   : std_logic_vector(6 downto 0);
    signal hour_out  : std_logic_vector(6 downto 0);
    signal day_out   : std_logic_vector(6 downto 0);
    signal month_out : std_logic_vector(6 downto 0);
    signal year_out  : std_logic_vector(15 downto 0);

    -- Clock period definition (100MHz = 10ns)
    constant clk_period : time := 10 ns;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut: clock port map (
        clk => clk, reset => reset, start => start, ini_new => ini_new,
        csec_ini => csec_ini, sec_ini => sec_ini, min_ini => min_ini,
        hour_ini => hour_ini, day_ini => day_ini, month_ini => month_ini,
        year_ini => year_ini,
        csec => csec_out, sec => sec_out, min => min_out,
        hour => hour_out, day => day_out, month => month_out,
        year => year_out
    );

    -- Clock generation process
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
        wait for 100 ns;
        reset <= '0';
        wait for 100 ns;

        -- 2. Set initial time to Dec 31st, 2003, 23:59:59:90
        -- We want to see the transition to Jan 1st, 2004 (Leap Year)
        csec_ini  <= std_logic_vector(to_unsigned(90, 7));
        sec_ini   <= std_logic_vector(to_unsigned(59, 7));
        min_ini   <= std_logic_vector(to_unsigned(59, 7));
        hour_ini  <= std_logic_vector(to_unsigned(23, 7));
        day_ini   <= std_logic_vector(to_unsigned(31, 7));
        month_ini <= std_logic_vector(to_unsigned(12, 7));
        year_ini  <= std_logic_vector(to_unsigned(2003, 16));
        
        ini_new <= '1';
        wait for clk_period;
        ini_new <= '0';
        wait for clk_period;

        -- 3. Start the clock
        start <= '1';
        
        -- NOTE: Since 1 csec takes 1,000,000 cycles (10ms), 
        -- real-time simulation would be very slow.
        -- In your simulator, you might want to run for at least 200ms
        -- to see the year change.
        
        wait for 5 ms; 

        -- 4. Fast Forward Test: To test February 29th
        -- Set date to Feb 28th, 2004
        start <= '0';
        day_ini   <= std_logic_vector(to_unsigned(28, 7));
        month_ini <= std_logic_vector(to_unsigned(2, 7));
        year_ini  <= std_logic_vector(to_unsigned(2004, 16));
        ini_new <= '1';
        wait for clk_period;
        ini_new <= '0';
        start <= '1';
        
        -- Wait to see if it goes to Feb 29th (correct) or March 1st (wrong)
        wait for 5 ms;

        -- End simulation
        wait;
    end process;

end sim;
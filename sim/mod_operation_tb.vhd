library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_mod_operation is
-- Testbench has no ports
end tb_mod_operation;

architecture Behavioral of tb_mod_operation is

    -- Component Declaration for the Unit Under Test (UUT)
    component mod_operation
        Port (
            clk    : in  STD_LOGIC;
            reset  : in  STD_LOGIC;
            start  : in  STD_LOGIC;
            A      : in  STD_LOGIC_VECTOR (15 downto 0);
            B      : in  STD_LOGIC_VECTOR (15 downto 0);
            result : out STD_LOGIC_VECTOR (15 downto 0);
            done   : out STD_LOGIC
        );
    end component;

    -- Signals to connect to UUT
    signal clk    : STD_LOGIC := '0';
    signal reset  : STD_LOGIC := '0';
    signal start  : STD_LOGIC := '0';
    signal A      : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal B      : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal result : STD_LOGIC_VECTOR (15 downto 0);
    signal done   : STD_LOGIC;

    -- Clock period definition
    constant clk_period : time := 10 ns;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut: mod_operation
        port map (
            clk    => clk,
            reset  => reset,
            start  => start,
            A      => A,
            B      => B,
            result => result,
            done   => done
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
        wait for 20 ns;	
        reset <= '0';
        wait for clk_period * 2;

        -------------------------------------------------------
        -- TEST CASE 1: 2000 mod 400 (Expected Result: 0)
        -------------------------------------------------------
        A <= std_logic_vector(to_unsigned(2000, 16));
        B <= std_logic_vector(to_unsigned(400, 16));
        start <= '1';
        wait for clk_period;
        start <= '0';

        -- Wait for the 'done' signal to go high
        wait until done = '1';
        
        -- Check result
        assert (unsigned(result) = 0) 
            report "Test Case 1 Failed: 2000 mod 400 should be 0" 
            severity error;
        
        wait for clk_period * 5; -- Small gap between tests

        -------------------------------------------------------
        -- TEST CASE 2: 10 mod 3 (Expected Result: 1)
        -------------------------------------------------------
        A <= std_logic_vector(to_unsigned(10, 16));
        B <= std_logic_vector(to_unsigned(3, 16));
        start <= '1';
        wait for clk_period;
        start <= '0';

        wait until done = '1';

        assert (unsigned(result) = 1) 
            report "Test Case 2 Failed: 10 mod 3 should be 1" 
            severity error;

        -- End of Simulation
        wait for 100 ns;
        report "Simulation Finished Successfully!";
        wait;
    end process;

end Behavioral;
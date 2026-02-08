----------------------------------------------------------------------------------
-- Testbench for text_screen_top
----------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_text_screen_top_tb is
end tb_text_screen_top_tb;

architecture sim of tb_text_screen_top_tb is

    -- Component declaration
    component text_screen_top
        port (
            clk       : in  std_logic;
            reset     : in  std_logic;
            day       : in  std_logic_vector(2 downto 0);
            day_new   : in  std_logic;
            hsync     : out std_logic;
            vsync     : out std_logic;
            rgb       : out std_logic_vector(2 downto 0)
        );
    end component;

    -- Signals to connect to DUT
    signal clk      : std_logic := '0';
    signal reset    : std_logic := '0';
    signal day      : std_logic_vector(2 downto 0) := (others => '0');
    signal day_new  : std_logic := '0';
    signal hsync    : std_logic;
    signal vsync    : std_logic;
    signal rgb      : std_logic_vector(2 downto 0);

    -- Clock period
    constant CLK_PERIOD : time := 10 ns;  -- 100 MHz

begin

    --------------------------------------------------------------------------
    -- Instantiate DUT
    --------------------------------------------------------------------------
    DUT : text_screen_top
        port map (
            clk     => clk,
            reset   => reset,
            day     => day,
            day_new => day_new,
            hsync   => hsync,
            vsync   => vsync,
            rgb     => rgb
        );

    --------------------------------------------------------------------------
    -- Clock generation
    --------------------------------------------------------------------------
    clk_process : process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

    --------------------------------------------------------------------------
    -- Stimulus process
    --------------------------------------------------------------------------
    stim_proc : process
    begin
        -- Apply reset
        reset <= '1';
        wait for 100 ns;
        reset <= '0';
        wait for 100 ns;

        -- Write MONDAY
        day <= "000";  -- 0 = Monday
        day_new <= '1';
        wait for CLK_PERIOD;
        day_new <= '0';
        wait for 20 ms;

        -- Write WEDNESDAY
        day <= "010";  -- 2 = Wednesday
        day_new <= '1';
        wait for CLK_PERIOD;
        day_new <= '0';
        wait for 20 ms;

        -- Write FRIDAY
        day <= "100";  -- 4 = Friday
        day_new <= '1';
        wait for CLK_PERIOD;
        day_new <= '0';
        wait for 20 ms;

        -- Finish simulation
        wait for 50 ns;
        assert false report "Simulation finished" severity note;
        wait;
    end process;

end architecture;

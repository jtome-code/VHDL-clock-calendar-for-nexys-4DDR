library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity day_prediction_tb is
end day_prediction_tb;

architecture sim of day_prediction_tb is

    -- DUT signals
    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';
    signal day      : std_logic_vector(4 downto 0);
    signal month    : std_logic_vector(3 downto 0);
    signal year     : std_logic_vector(13 downto 0);
    signal day_new  : std_logic;
    signal is_leap  : std_logic;
    signal week_day : std_logic_vector(2 downto 0);

    constant CLK_PERIOD : time := 10 ns;

begin

    ----------------------------------------------------------------------------
    -- Clock generation
    ----------------------------------------------------------------------------
    clk <= not clk after CLK_PERIOD/2;

    ----------------------------------------------------------------------------
    -- DUT instantiation
    ----------------------------------------------------------------------------
    dut : entity work.day_prediction
    port map (
        clk       => clk,
        reset     => reset,
        day       => day,
        month     => month,
        year      => year,
        day_new   => day_new,
        is_leap   => is_leap,
        week_day  => week_day
    );

    ----------------------------------------------------------------------------
    -- Stimulus process
    ----------------------------------------------------------------------------
    stim_proc : process
    begin
        -- Reset
        day_new <= '0';
        day     <= (others => '0');
        month   <= std_logic_vector(to_unsigned(1,4));
        year    <= (others => '0');
        is_leap <= '0';

        wait for 50 ns;
        reset <= '0';

        ------------------------------------------------------------------------
        -- Test 1: 01/01/2000 → Saturday (5)
        ------------------------------------------------------------------------
        year    <= std_logic_vector(to_unsigned(2000,14));
        month   <= std_logic_vector(to_unsigned(1,4));
        day     <= std_logic_vector(to_unsigned(1,5));
        is_leap <= '1';

        day_new <= '1';
        wait for CLK_PERIOD;
        day_new <= '0';

        wait for 300 ns;

        ------------------------------------------------------------------------
        -- Test 2: 29/02/2024 → Thursday (3)
        ------------------------------------------------------------------------
        year    <= std_logic_vector(to_unsigned(2024,14));
        month   <= std_logic_vector(to_unsigned(2,4));
        day     <= std_logic_vector(to_unsigned(29,5));
        is_leap <= '1';

        day_new <= '1';
        wait for CLK_PERIOD;
        day_new <= '0';

        wait for 300 ns;
        
        ------------------------------------------------------------------------
        -- Test 3: 31/12/1550 → Sunday (6)
        ------------------------------------------------------------------------
        year    <= std_logic_vector(to_unsigned(1550,14));
        month   <= std_logic_vector(to_unsigned(12,4));
        day     <= std_logic_vector(to_unsigned(31,5));
        is_leap <= '0';

        day_new <= '1';
        wait for CLK_PERIOD;
        day_new <= '0';

        wait for 300 ns;
        
        ------------------------------------------------------------------------
        -- Test 4: 28/02/1800 → Friday (4)
        ------------------------------------------------------------------------
        year    <= std_logic_vector(to_unsigned(1800,14));
        month   <= std_logic_vector(to_unsigned(2,4));
        day     <= std_logic_vector(to_unsigned(28,5));
        is_leap <= '0';

        day_new <= '1';
        wait for CLK_PERIOD;
        day_new <= '0';

        wait for 300 ns;
        
        ------------------------------------------------------------------------
        -- Test 5: 24/06/1883 → Sunday (6)
        ------------------------------------------------------------------------
        year    <= std_logic_vector(to_unsigned(1883,14));
        month   <= std_logic_vector(to_unsigned(6,4));
        day     <= std_logic_vector(to_unsigned(24,5));
        is_leap <= '0';

        day_new <= '1';
        wait for CLK_PERIOD;
        day_new <= '0';

        wait for 300 ns;

        ------------------------------------------------------------------------
        -- Test 6: 31/12/1999 → Friday (4)
        ------------------------------------------------------------------------
        year    <= std_logic_vector(to_unsigned(1999,14));
        month   <= std_logic_vector(to_unsigned(12,4));
        day     <= std_logic_vector(to_unsigned(31,5));
        is_leap <= '0';

        day_new <= '1';
        wait for CLK_PERIOD;
        day_new <= '0';

        wait for 300 ns;

        ------------------------------------------------------------------------
        -- End simulation
        ------------------------------------------------------------------------
        wait;
    end process;

end sim;
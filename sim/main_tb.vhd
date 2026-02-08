----------------------------------------------------------------------------------
-- Testbench for Main Top Module
----------------------------------------------------------------------------------
-- This testbench verifies the integration of:
--  - Clock mode
--  - Time Configuration mode
--  - Date Configuration mode
--  - Timer mode
--  - Stop watch mode
--  - Display and BCD conversion
----------------------------------------------------------------------------------

----------------------------------------------------------------------------------
-- IMPORTANT NOTE: For simulation, change the values of the counters in timer,
--                 clock and debouncing modules so that simulation doesn't take
--                 an infinite amount of time
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity main_tb is
end main_tb;

architecture Behavioral of main_tb is

    -------------------------------------------------------------------------
    -- Constants
    -------------------------------------------------------------------------
    constant CLK_PERIOD : time := 10 ns; -- 100 MHz clock

    -------------------------------------------------------------------------
    -- DUT Signals
    -------------------------------------------------------------------------
    signal clk : std_logic := '0';
    signal reset : std_logic := '0';
    signal set : std_logic := '0';
    signal up : std_logic := '0';
    signal down : std_logic := '0';
    signal left : std_logic := '0';
    signal right : std_logic := '0';
    signal on_off : std_logic := '0';
    signal mode : std_logic_vector(2 downto 0) := "000";

    signal display_vector : std_logic_vector(7 downto 0);
    signal seg7_code : std_logic_vector(6 downto 0);

begin

    -------------------------------------------------------------------------
    -- DUT Instantiation
    -------------------------------------------------------------------------
    DUT : entity work.main
    port map (
        clk => clk,
        reset => reset,
        set => set,
        up => up,
        down => down,
        left => left,
        right => right,
        on_off => on_off,
        mode => mode,
        display_vector => display_vector,
        seg7_code => seg7_code
    );

    -------------------------------------------------------------------------
    -- Clock Generation
    -------------------------------------------------------------------------
    clk_process : process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -------------------------------------------------------------------------
    -- Stimulus Process
    -------------------------------------------------------------------------
    stim_proc : process
    begin

        ---------------------------------------------------------------------
        -- Global Reset
        ---------------------------------------------------------------------
        reset <= '1';
        wait for 100 ns;
        reset <= '0';
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Turn system ON (Clock default mode)
        ---------------------------------------------------------------------
        on_off <= '1';
        mode <= "000"; -- Clock mode
        wait for 50 ns;
        
        ---------------------------------------------------------------------
        -- Enter Date Configuration Mode
        ---------------------------------------------------------------------
        mode <= "110"; -- Date configuration mode
        wait for 50 ns;

        -- Start configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50ns;

        -- Increase year1
        for i in 1 to 4 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase months
        for i in 1 to 1 loop -- February
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase days
        for i in 1 to 26 loop -- February 29 2004 (leap year)
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;
        
        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;
        
        -- Increase year1 to see if day moves to 28
        for i in 1 to 3 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;


        -- Confirm configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Enter Timer Mode
        ---------------------------------------------------------------------
        mode <= "010"; -- Timer mode
        wait for 50 ns;

        -- Start timer configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50ns;

        -- Set timer values
        -- csec config
        for i in 1 to 1 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50ns;
        end loop;

        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50ns;

        -- sec config
        for i in 1 to 1 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50ns;
        end loop;

        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50ns;

        -- min config
        for i in 1 to 2 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50ns;
        end loop;

        -- Start timer
        set <= '1';
        wait for 50 ns;
        set <= '0';

        -- Let timer run
        wait for 1 us;

        -- Stops timer
        set <= '1';
        wait for 50 ns;
        set <= '0';

        ---------------------------------------------------------------------
        -- Enter Time Configuration Mode
        ---------------------------------------------------------------------
        mode <= "001"; -- Configuration mode
        wait for 50 ns;

        -- Start configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50ns;

        -- Increase csec
        for i in 1 to 1 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left 2 times
        for i in 1 to 2 loop
            left <= '1';
            wait for 50 ns;
            left <= '0';
            wait for 50 ns;
        end loop;

        -- Increase minutes
        for i in 1 to 5 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase hours
        for i in 1 to 23 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Confirm configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Return to Clock Mode (should load new values)
        ---------------------------------------------------------------------
        mode <= "000";
        wait for 1 us;

        ---------------------------------------------------------------------
        -- Enter Stop Watch Mode
        ---------------------------------------------------------------------
        mode <= "011"; -- Stop Watch mode
        wait for 50 ns;

        -- Start Stop Watch
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 500 ns;

        -- Stop Stop Watch
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50 ns;

         ---------------------------------------------------------------------
        -- Enter Date View Mode
        ---------------------------------------------------------------------
        mode <= "100"; -- Date view mode
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Enter Date Configuration Mode
        ---------------------------------------------------------------------
        mode <= "110"; -- Date configuration mode
        wait for 50 ns;

        -- Start configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50ns;

        -- Increase year1
        for i in 1 to 4 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase year2 --2004 Leap year
        for i in 1 to 20 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase months
        for i in 1 to 2 loop -- February
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase days
        for i in 1 to 29 loop -- February 29 2004 (leap year)
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;


        -- Confirm configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Enter Date View Mode
        ---------------------------------------------------------------------
        mode <= "100"; -- Date view mode
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Return to Clock Mode
        ---------------------------------------------------------------------
        mode <= "000";
        wait for 200 ns;

        ---------------------------------------------------------------------
        -- Return to Clock Mode
        ---------------------------------------------------------------------
        mode <= "000";
        wait for 10 ms;

        ---------------------------------------------------------------------
        -- Enter Date View Mode
        ---------------------------------------------------------------------
        mode <= "100"; -- Date view mode
        -- Month and day should change to 01/03/2004
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Enter Date Configuration Mode
        ---------------------------------------------------------------------
        mode <= "110"; -- Date configuration mode
        wait for 50 ns;

        -- Start configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50ns;

        -- Increase year1
        for i in 1 to 25 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase year2 --2025 Not Leap year
        for i in 1 to 20 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase months
        for i in 1 to 12 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase days
        for i in 1 to 31 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;


        -- Confirm configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Enter Date View Mode
        ---------------------------------------------------------------------
        mode <= "100"; -- Date view mode
        -- Month and day should change to 31/12/2025
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Enter Time Configuration Mode
        ---------------------------------------------------------------------
        mode <= "001"; -- Configuration mode
        wait for 50 ns;

        -- Start configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50ns;

        -- Increase csec
        for i in 1 to 1 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left 2 times
        for i in 1 to 2 loop
            left <= '1';
            wait for 50 ns;
            left <= '0';
            wait for 50 ns;
        end loop;

        -- Increase minutes
        for i in 1 to 59 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase hours
        for i in 1 to 23 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Confirm configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Return to Clock Mode
        ---------------------------------------------------------------------
        mode <= "000";
        wait for 4 ms;

        ---------------------------------------------------------------------
        -- Enter Date View Mode
        ---------------------------------------------------------------------
        mode <= "100"; -- Date view mode
        -- Date should change to 01/01/2026
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Enter Date Configuration Mode
        ---------------------------------------------------------------------
        mode <= "110"; -- Date configuration mode
        wait for 50 ns;

        -- Start configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50ns;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase year2 --2000 Leap year
        for i in 1 to 20 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase months
        for i in 1 to 2 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase days
        for i in 1 to 29 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;


        -- Confirm configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Enter Date View Mode
        ---------------------------------------------------------------------
        mode <= "100"; -- Date view mode
        -- Month and day should change to 01/03/2004
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Enter Time Configuration Mode
        ---------------------------------------------------------------------
        mode <= "001"; -- Configuration mode
        wait for 50 ns;

        -- Start configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50ns;

        -- Increase csec
        for i in 1 to 1 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left 2 times
        for i in 1 to 2 loop
            left <= '1';
            wait for 50 ns;
            left <= '0';
            wait for 50 ns;
        end loop;

        -- Increase minutes
        for i in 1 to 59 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Move left
        left <= '1';
        wait for 50 ns;
        left <= '0';
        wait for 50 ns;

        -- Increase hours
        for i in 1 to 23 loop
            up <= '1';
            wait for 50 ns;
            up <= '0';
            wait for 50 ns;
        end loop;

        -- Confirm configuration
        set <= '1';
        wait for 50 ns;
        set <= '0';
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Return to Clock Mode
        ---------------------------------------------------------------------
        mode <= "000";
        wait for 4 ms;

        ---------------------------------------------------------------------
        -- Enter Date View Mode
        ---------------------------------------------------------------------
        mode <= "100"; -- Date view mode
        -- Month and day should change to 01/03/2004
        wait for 50 ns;

        ---------------------------------------------------------------------
        -- Turn system OFF
        ---------------------------------------------------------------------
        on_off <= '0';
        wait for 50 ns;


        ---------------------------------------------------------------------
        -- End simulation
        ---------------------------------------------------------------------
        wait;
    end process;

end Behavioral;

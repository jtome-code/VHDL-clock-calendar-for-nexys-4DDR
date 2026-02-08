-------------------------------
-- 7seg driver
-------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- This module receives eight BCD digits and displays them in eight displays
-- The out_BCD number have to be decoded before it goes to the displays cathode
-- Displays have common anode, so out_display is used to multiplex each one with 1kHz frequency

entity seg7_Driver is
    Port (
         clk : in STD_LOGIC;
         reset : in STD_LOGIC;
         start : in STD_LOGIC;
         BCD1, BCD2, BCD3, BCD4, BCD5, BCD6, BCD7, BCD8 : in STD_LOGIC_VECTOR (3 downto 0);
         out_BCD : out STD_LOGIC_VECTOR (3 downto 0); -- BCD digit to be displayed
         out_display : out STD_LOGIC_VECTOR (7 downto 0) -- display out (8 bits - one for each display)
         );
end seg7_Driver;

architecture Behavioral of seg7_Driver is

signal clk_count : unsigned (19 downto 0) := (others => '0'); -- Clock cycle counter
signal display_count : unsigned (2 downto 0) := "000"; -- To change the ON display (from 0 to 4)

begin

-- Process to change display_count in a loop way
-- display_count frequency is 5kHz so it should count clk 200000 times
-- Mux clk_count = FPGA freq / MUX freq
-- display_count tells us which display is to turn on
-- This signal increases 1 unit every 0.2ms
-- It goes in loop, when its value is 7 go to 0 again
-- Each display ticks every 1ms (5displays x 0.2ms)
    process (clk, reset)
    begin
        if (reset = '1') then
            clk_count <= (others => '0');
            display_count <= "000"; -- Starts with 0
        elsif (rising_edge(clk)) then
            if (clk_count = 199999) then
                clk_count <= (others => '0'); -- Resets clk_count to start again in the next clock cycle
                if (display_count = "111") then -- Goes until 4, then goes to zero again
                    display_count <= "000";
                else
                    display_count <= display_count + 1;
                end if;
            else
                clk_count <= clk_count + 1;
            end if;
        end if;
    end process;

-- Process to multiplex wich display is on and wich digit to be displayed
-- out_display is a set of 5 bits: the zero location on the set decide wich display is on
-- Example: out_display = 11111110 turns the most right display
-- For each case num signal receives a digit value (1,2..)
    process (display_count, start)
    begin
        -- Display only works if start is 1 (on/off)
        if(start = '1') then
            case (display_count) is
                when "000" =>
                    -- Turns ON display 1
                    out_display <= "11111110";
                    -- Sends BCD1
                    out_BCD <= BCD1;
                when "001" =>
                    -- Turns ON display 2
                    out_display <= "11111101";
                    -- Sends BCD2
                    out_BCD <= BCD2;
                when "010" =>
                    -- Turns ON display 3
                    out_display <= "11111011";
                    -- Sends BCD3
                    out_BCD <= BCD3;
                when "011" =>
                    -- Turns ON display 4
                    out_display <= "11110111";
                    -- Sends BCD4
                    out_BCD <= BCD4;
                when "100" =>
                    -- Turns ON display 5
                    out_display <= "11101111";
                    -- Sends BCD5
                    out_BCD <= BCD5;
                when "101" =>
                    -- Turns ON display 6
                    out_display <= "11011111";
                    -- Sends BCD6
                    out_BCD <= BCD6;
                when "110" =>
                    -- Turns ON display 7
                    out_display <= "10111111";
                    -- Sends BCD7
                    out_BCD <= BCD7;
                when "111" =>
                    -- Turns ON display 8
                    out_display <= "01111111";
                    -- Sends BCD8
                    out_BCD <= BCD8;
                when others =>
                    -- Turns OFF all displays
                    out_display <= "11111111";
                    -- Sends 0 to BCD
                    out_BCD <= (others => '0');
            end case;

        else
            out_display <= "11111111";
            out_BCD <= (others => '0');
        end if;
    end process;
end Behavioral;


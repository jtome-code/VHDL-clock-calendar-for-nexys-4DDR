-------------------------------
-- Date Bin to BCD converter
------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- This module converts a set of values day, month and year from binary to BCD
-- The day and month values are numbers with 7 bits, and are converted in 2 BCD digits
-- The year is a number with 16 bits and is converted to 4 BCD digits
-- It uses the module bin2BCD to convert each value when required
-- It receives 4 start pulses: one for each conversion

entity date_bin2BCD is
    Port ( 
       clk : in STD_LOGIC;
       reset : in STD_LOGIC;
       start_day, start_month, start_year : in STD_LOGIC;
       day_bin, month_bin : in STD_LOGIC_VECTOR (6 downto 0);
       year_bin : in STD_LOGIC_VECTOR (15 downto 0);
       BCD1_day, BCD2_day : out STD_LOGIC_VECTOR (3 downto 0);
       BCD1_month, BCD2_month : out STD_LOGIC_VECTOR (3 downto 0);
       BCD1_year, BCD2_year, BCD3_year, BCD4_year : out STD_LOGIC_VECTOR (3 downto 0);
       ready_day, ready_month, ready_year : out STD_LOGIC;
       done_day, done_month, done_year : out STD_LOGIC
    );
end date_bin2BCD;

architecture Structural of date_bin2BCD is
begin

    -----------------------------------------------------------------------------------------------
    -- Module instantiation
    -----------------------------------------------------------------------------------------------
    conv_day2BCD: entity work.bin2BCD
    port map (
        clk => clk,
        reset => reset,
        start => start_day,
        num => day_bin,
        BCD1 => BCD1_day, BCD2 => BCD2_day,
        ready => open,
        done => done_day
    );
    conv_month2BCD: entity work.bin2bcd
    port map (
        clk => clk,
        reset => reset,
        start => start_month,
        num => month_bin,
        BCD1 => BCD1_month, BCD2 => BCD2_month,
        ready => open,
        done => done_month
    );
    conv_year2BCD: entity work.conv_year2bcd
    port map (
        clk => clk,
        reset => reset,
        start => start_year,
        num => year_bin,
        BCD1 => BCD1_year, BCD2 => BCD2_year, BCD3 => BCD3_year, BCD4 => BCD4_year,
        ready => open,
        done => done_year
    );

end Structural;

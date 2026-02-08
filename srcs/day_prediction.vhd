----------------------------------------------------------------------------------
-- Text Screen Module
----------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

----------------------------------------------------------------------------------
-- Description
----------------------------------------------------------------------------------
-- This module predicts the day of the week based on the date
-- 0 = monday, 1 = tuesday ..., 6 = sunday
-- The prediction is valid for the gregorian calendar
-- Dates bellow 1582 give incorrect outputs
-- The formula adds the number of days from 01/01/0001 to the input day
-- Assuming the calendar started on monday (true if we go backwards on the gregorian)
-- Because the sequence of days have a period of 400 years
-- The first 400 years offset (how far from monday is 01/01/year) are saved in ROM
-- Then year mod 400 forms the index of the ROM
-- It's to see "where in the 400 year cycle is this year"
-- Ex.: year 2024 is the same day as year 24, so 01/01/2024 is the same as 01/01/2024
--      which corresponds to rom_offset (2024 mod 400) = rom_offset (24)
-- Then, to the offset the nº of days from Jan to the corresponding month is added
-- This number of days is fixed, so it is saved on another ROM
-- If the year is leap and the month is after Feb we add +1 to compensate 29/02
-- which is not considered on the ROM
-- Finally, the days of the corresponding month are added (day - 1)
-- To the result, we do a mod 7 opetation to "encapsulate" the result in the 7day week
-- rom_offset (0) = 5 as an exception because years multiple of 400 are all in a 
-- saturday, and the year 0 doesn't exist in the calendar
-- We do the mod 7 operation in the rom because of the property (a+b) mod 7 = (a mod 7 + b) mod 7 
-- So, we calculate A to see "where in the 400 years cycle is our date"
-- Then week_day is calculated as "where in the 7 day week is A"
-- Calculations are separated because mod operation takes several clk cycles
----------------------------------------------------------------------------------
-- 
----------------------------------------------------------------------------------

entity day_prediction is
    port (
        clk, reset      : in std_logic;
        day             : in std_logic_vector (6 downto 0);
        month           : in std_logic_vector (6 downto 0);
        year            : in std_logic_vector (15 downto 0);
        day_new         : in std_logic;
        is_leap         : in std_logic;
        week_day        : out std_logic_vector(2 downto 0);
        done            : out std_logic;
    );
end day_prediction;

architecture behavioural of day_prediction is

    type rom_offset is array (0 to 399) of unsigned(2 downto 0);
    
    -- This function generates a ROM memory with the values of (365*year + # leap_years) mod 7
    -- on each position, from year 0 to 399 (cycle of days)
    function gen_offset_rom return rom_offset is
        variable rom : rom_offset;
        variable y   : integer;
        variable v   : integer;
    begin
        for i in 0 to 399 loop
            y := i;
            if (i = 0) then
                v := 5;
            else
            v := y
                 + ((y-1) / 4)
                 - ((y-1) / 100)
                 - 1;
            end if;
            rom(i) := to_unsigned(v mod 7, 3);
        end loop;
        return rom;
    end function;
    
    constant ROM_OFFSET_MEM : rom_offset := gen_offset_rom;
    
    type rom_month is array (0 to 11) of unsigned(8 downto 0);
    constant DAYS_BEFORE_MONTH : rom_month := (
        "000000000", -- Janeiro 0
        "000011111",   -- Fevereiro 31
        "000111011",   -- Março 59
        "001011010",   -- Abril 90
        "001111000",   -- Maio 120
        "010010111",  -- Junho 151
        "010110101",  -- Julho 181
        "011010100",  -- Agosto 212
        "011110011",  -- Setembro 243
        "100010001", -- Outubro 273
        "100110000", -- Novembro 304
        "101001110"  -- Dezembro 334
    );

    -- Auxiliary signals
    signal offset        : unsigned (2 downto 0);
    signal days_to_month : unsigned (8 downto 0);
    signal leap_year     : unsigned (0 downto 0);
    signal days          : unsigned (4 downto 0);
    signal year_mod_400       : std_logic_vector (15 downto 0);
    signal A_mod_7         : std_logic_vector (15 downto 0);
    signal A             : std_logic_vector (15 downto 0);
    signal done_400, done_7 : std_logic;
    signal start_mod_7   : std_logic;

begin

    -----------------------------------------------------------------------------------------------
    -- Module instantiation
    -----------------------------------------------------------------------------------------------
    modulo_400 : entity work.mod_operation
    port map (
        clk       => clk,
        reset     => reset,
        start     => day_new,
        A         => std_logic_vector(resize(unsigned(year), 16)),
        B         => std_logic_vector(to_unsigned(400,16)),
        result    => year_mod_400,
        done      => done_400
    );
    
    modulo_7  : entity work.mod_operation
    port map (
        clk       => clk,
        reset     => reset,
        start     => start_mod_7,
        A         => A,
        B         => std_logic_vector(to_unsigned(7,16)),
        result    => A_mod_7,
        done      => done_7
    );

    leap_year <= "1" when (is_leap = '1' and unsigned (month) > 2) else "0";
    
    -- Days to month process
    process (month)
    begin
        -- Ensure month is [1, 12]
        if unsigned(month) >= 1 and unsigned(month) <= 12 then
            days_to_month <= DAYS_BEFORE_MONTH(to_integer(unsigned(month)) - 1);
        else
            days_to_month <= (others => '0');
        end if;
    end process;

    -- Auxiliary calculation process
    process(done_400)
    begin
        if done_400 = '1'then
            A <= std_logic_vector(
                    resize(unsigned (ROM_OFFSET_MEM (to_integer (unsigned (year_mod_400)))),16) + 
                    resize(days_to_month,16) +
                    resize(leap_year,16) +
                    resize(unsigned(day),16) -1
                 );
            -- Start week day calculation
            start_mod_7 <= '1';
        else
            start_mod_7 <= '0';
        end if;
    end process;
    
    -- Week day calculation
    process(done_7)
    begin
        if done_7 = '1'then
            week_day <=  std_logic_vector (resize (unsigned (A_mod_7), 3));
            done <= '1';
        else
            done <= '0';
        end if;
    end process;

end behavioural;
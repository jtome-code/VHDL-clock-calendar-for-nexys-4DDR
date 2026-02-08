----------------------------------------------------------------------------------
-- Clock Module
----------------------------------------------------------------------------------

-- This module counts centiseconds, seconds, minutes and hours
-- It starts with initial values csec_ini, sec_ini, min_ini, hour_ini
-- The outputs are in binary format
-- To display the values in 7seg displays the values must be converted to BCD and 7seg
-- To simplify conversion, all numbers have 7 bits and will be converted to 2 BCD digits (max 99)

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity clock is
    Port (
        -- Inputs
        clk : in STD_LOGIC;
        reset : in STD_LOGIC;
        start : in STD_LOGIC; -- To turn the clock ON/OFF
        ini_new : in STD_LOGIC; -- To inform there are new initial values | should be a pulse
        csec_ini : in STD_LOGIC_VECTOR (6 downto 0); -- Initial cseconds value: 0-99 (7bits needed)
        sec_ini : in STD_LOGIC_VECTOR (6 downto 0); -- Initial seconds value: 0-60 (6bits needed, 7 used for simplicity)
        min_ini : in STD_LOGIC_VECTOR (6 downto 0); -- Initial minutes value: 0-60 (6bits needed, 7 used for simplicity)
        hour_ini : in STD_LOGIC_VECTOR (6 downto 0); -- Initial hour value: 0-24 (5bits needed, 7 used for simplicity)
        day_ini : in STD_LOGIC_VECTOR (6 downto 0); -- Initial day value: 0-24 (5bits needed, 7 used for simplicity)
        month_ini : in STD_LOGIC_VECTOR (6 downto 0); -- Initial month value: 0-24 (5bits needed, 7 used for simplicity)
        year_ini : in STD_LOGIC_VECTOR (15 downto 0); -- Initial year value: 0-24 (14bits needed, 31 days)
        -- Outputs
        csec : out STD_LOGIC_VECTOR (6 downto 0); -- Output cseconds value: 0-99 (7bits needed, 7 used for simplicity)
        sec : out STD_LOGIC_VECTOR (6 downto 0); -- Output seconds value: 0-60 (6bits needed, 7 used for simplicity)
        min : out STD_LOGIC_VECTOR (6 downto 0); -- Output minutes value: 0-60 (6bits needed, 7 used for simplicity)
        hour : out STD_LOGIC_VECTOR (6 downto 0); -- Output hour value: 0-24 (5bits needed, 7 used for simplicity)
        day : out STD_LOGIC_VECTOR (6 downto 0); -- Output day value: 0-24 (5bits needed, 7 used for simplicity)
        month : out STD_LOGIC_VECTOR (6 downto 0); -- Output month value: 0-24 (5bits needed, 7 used for simplicity)
        year : out STD_LOGIC_VECTOR (15 downto 0); -- Output year value: 0-65536
        week_day : out STD_LOGIC_VECTOR (2 downto 0);
        new_day : out STD_LOGIC
    );
end clock;

architecture Behavioral of clock is

signal csec_enable : std_logic; -- To tick the minimum time of the clock
signal clk_count : unsigned (19 downto 0); -- To count the nº of clk cycles to increment deca seconds | 20 bits needed (1 000 000 counts is 1 csec)
signal csec_count : unsigned (6 downto 0); -- To count the nº of deca seconds to increment seconds
signal sec_count : unsigned (6 downto 0); -- To count the nº of seconds to increment minutes
signal min_count : unsigned (6 downto 0); -- To count the nº of minutes to increment hours
signal hour_count : unsigned (6 downto 0); -- To count the nº of hours to increment days
signal day_count : unsigned (6 downto 0); -- To count the nº of days to increment months
signal month_count : unsigned (6 downto 0); -- To count the nº of months to increment years
signal year_count : unsigned (15 downto 0); -- To count the nº of years

-- Leap year detector signals
signal leap_year : std_logic; -- Leap year condition
signal max_day : unsigned (4 downto 0); -- Maximum days of the month
signal ready_100, ready_400 : std_logic := '0';

-- Week day prediction signals
signal predict_day : std_logic; -- To start prediction

----------------------------------------------------------------------------------
-- MOD 100 and 400 Operation Modules Signals
----------------------------------------------------------------------------------
signal A_100, A_400 : std_logic_vector (15 downto 0); -- Dividends of mod modules
signal year_mod_100, year_mod_400 : std_logic_vector (15 downto 0); -- Outputs of mod modules
signal start_mod_100, start_mod_400 : std_logic;
signal done_mod_100, done_mod_400 : std_logic;

begin

    -----------------------------------------------------------------------------------------------
    -- Module instantiation
    -----------------------------------------------------------------------------------------------
    day_of_week: entity work.day_prediction
    port map (
        clk => clk,
        reset => reset,
        day => std_logic_vector(day_count),
        month => std_logic_vector(month_count),
        year => std_logic_vector(year_count),
        day_new => predict_day,
        is_leap => leap_year,
        week_day => week_day,
        done => new_day
    );
    -- To perform operation year mod 100
    mod_100: entity work.mod_operation
    port map (
        clk => clk,
        reset => reset,
        start => start_mod_100,
        A => A_100,
        B => std_logic_vector(to_unsigned(100,16)),
        result => year_mod_100,
        done => done_mod_100
    );

    -- To perform operation year mod 400
    mod_400: entity work.mod_operation
    port map (
        clk => clk,
        reset => reset,
        start => start_mod_400,
        A => A_400,
        B => std_logic_vector(to_unsigned(400,16)),
        result => year_mod_400,
        done => done_mod_400
    );

    -- Process to generate csec_enable every 10ms
    process (clk, reset)
    begin

        if (reset = '1') then

            clk_count <= (others => '0');
            csec_enable <= '0';

        elsif (rising_edge(clk)) then

            if(clk_count = 999999) then -- Correct: 999999 | Put 9 for simulation

                csec_enable <= '1';
                clk_count <= (others => '0');

            else

                clk_count <= clk_count + 1;
                csec_enable <= '0';

            end if;

        end if;

    end process;

    -- Leap year detector
    process(clk, reset)
    begin
        if reset = '1' then

            ready_100 <= '0'; -- Mod 100 operation not finished
            ready_400 <= '0'; -- Mod 400 operation not finished
            leap_year <= '1'; -- Default to year 2000

        elsif rising_edge(clk) then

            -- Operations in progress
            if start_mod_100 = '1' then ready_100 <= '0'; end if;
            if start_mod_400 = '1' then ready_400 <= '0'; end if;

            -- Operations finished
            if done_mod_100 = '1' then ready_100 <= '1'; end if;
            if done_mod_400 = '1' then ready_400 <= '1'; end if;

            -- If mod operations are finished
            if (ready_100 = '1') and (ready_400 = '1') then

                if unsigned(year_mod_400) = 0 then -- If the year is multiple of 400

                    leap_year <= '1';

                elsif unsigned(year_mod_100) = 0 then -- If the year is multiple of 100

                    leap_year <= '0';

                elsif year (1 downto 0) = "00" then  -- If the year is multiple of 4

                    leap_year <= '1';

                else

                    leap_year <= '0';

                end if;

            end if;

        end if;

    end process;

    --  Max days of the month
    process(month_count, leap_year)
    begin
        case to_integer(month_count) is
            when 1 | 3 | 5 | 7 | 8 | 10 | 12 =>
                max_day <= to_unsigned (31,5);
            when 4 | 6 | 9 | 11 =>
                max_day <= to_unsigned (30,5);
            when 2 =>
                if leap_year = '1' then
                    max_day <= to_unsigned (29,5);
                else
                    max_day <= to_unsigned (28,5);
                end if;
            when others =>
                max_day <= to_unsigned (31,5);
        end case;
    end process;


    -- Process to increment csec, sec, min and hour
    process (clk, reset)
    begin

        if (reset = '1') then
            csec_count <= (others => '0');
            sec_count <= (others => '0');
            min_count <= (others => '0');
            hour_count <= (others => '0');
            day_count <= to_unsigned (3,7);
            month_count <= to_unsigned (1,7);
            year_count <= to_unsigned (2000,16);

        elsif (rising_edge(clk)) then

            start_mod_100 <= '0';
            start_mod_400 <= '0';
            predict_day <= '1';

            -- If there are new initial values: "the clock was adjusted"
            if (ini_new = '1') then

                -- Updates initial time to start counting
                csec_count <= unsigned(csec_ini);
                sec_count <= unsigned(sec_ini);
                min_count <= unsigned(min_ini);
                hour_count <= unsigned(hour_ini);
                day_count <= unsigned(day_ini);
                month_count <= unsigned(month_ini);
                year_count  <= unsigned(year_ini);

                -- Enables leap year detection
                A_100 <= std_logic_vector(unsigned(year_ini));
                A_400 <= std_logic_vector(unsigned(year_ini));
                start_mod_100 <= '1';
                start_mod_400 <= '1';

            elsif (start = '1') then -- Clock ON

                -- The order might be confusing
                -- This conditions were constructed bakwards. Start at hours condition back till csec
                -- The increment of _count is done in the else condition because the comparison is with the last value of _count
                -- In the process, _count values are only assigned in the end
                -- This way we avoid the "off by one"
                if (csec_enable = '1') then

                    -- If csec WAS 99 after the last cycle then its time to reset and increment seconds
                    if (csec_count = 99) then
                        -- Resets csec_count
                        csec_count <= (others => '0');

                        -- If sec WAS 59 after the last cycle then its time to reset and increment minutes
                        if (sec_count = 59) then
                            -- Resets sec_count
                            sec_count <= (others => '0');

                            -- If min WAS 59 after the last cycle then its time to reset and increment hours
                            if (min_count = 59) then
                                -- Resets min_count
                                min_count <= (others => '0');

                                -- If hour WAS 23 after the last cycle then its time to reset and start a new day
                                if (hour_count = 23) then
                                    -- Resets hour_count
                                    hour_count <= (others => '0');

                                    -- If day WAS max_day after the last cycle then its time to reset and start a new month
                                    if (day_count >= max_day) then
                                        -- Resets day_count
                                        day_count <= to_unsigned (1,7);
                                        -- Predicts new week day
                                        predict_day <= '1';

                                        if (month_count = 12) then
                                        -- If month WAS 12 after the last cycle then its time to reset and start a new year
                                        month_count <= to_unsigned (1, 7);

                                            year_count <= year_count + 1;

                                            --------------- Leap year -----------------
                                            A_100 <= std_logic_vector(year_count + 1);
                                            A_400 <= std_logic_vector(year_count + 1);
                                            start_mod_100 <= '1';
                                            start_mod_400 <= '1';
                                            -------------------------------------------

                                        else
                                        -- Increments 1 month
                                        month_count <= month_count + 1;
                                        end if;

                                    else
                                        -- Increments 1 day
                                        day_count <= day_count + 1;
                                        -- Predicts new week day 
                                        predict_day <= '1';
                                    end if;

                                else
                                    -- Increments 1 hour
                                    hour_count <= hour_count + 1;

                                end if;

                            else
                                -- Increments 1 min
                                min_count <= min_count + 1;
                            end if;

                        else
                             -- Increments 1 sec
                                sec_count <= sec_count + 1;
                        end if;

                    else
                        -- Increments 1 csec
                        csec_count <= csec_count + 1;
                    end if;

                end if;
            end if;
        end if;
    end process;

csec <= std_logic_vector(csec_count);
sec <= std_logic_vector(sec_count);
min <= std_logic_vector(min_count);
hour <= std_logic_vector(hour_count);
day   <= std_logic_vector(day_count);
month <= std_logic_vector(month_count);
year  <= std_logic_vector(year_count);


end Behavioral;

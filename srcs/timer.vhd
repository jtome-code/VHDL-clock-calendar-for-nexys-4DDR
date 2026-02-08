----------------------------------------------------------------------------------
-- Timer Module
----------------------------------------------------------------------------------

-- This module counts time backwards
-- Decrements initial values of csec, sec, min and hours until zero, with the correct "time" frequency
-- We use a simple FSM to go from idle -> timer -> finish

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity timer is
    Port (
        clk : in STD_LOGIC;
        reset : in STD_LOGIC;
        start : in STD_LOGIC; -- To start the timer
        csec_ini : in STD_LOGIC_VECTOR (6 downto 0); -- Intial cseconds value: 0-99 (7bits needed)
        sec_ini : in STD_LOGIC_VECTOR (6 downto 0); -- Intial seconds value: 0-60 (6bits needed, 7 used for simplicity)
        min_ini : in STD_LOGIC_VECTOR (6 downto 0); -- Intial minutes value: 0-60 (6bits needed, 7 used for simplicity)
        hour_ini : in STD_LOGIC_VECTOR (6 downto 0); -- Intial hour value: 0-24 (5bits needed, 7 used for simplicity)
        csec : out STD_LOGIC_VECTOR (6 downto 0); -- Output cseconds value: 0-99 (7bits needed, 7 used for simplicity)
        sec : out STD_LOGIC_VECTOR (6 downto 0); -- Output seconds value: 0-60 (6bits needed, 7 used for simplicity)
        min : out STD_LOGIC_VECTOR (6 downto 0); -- Output minutes value: 0-60 (6bits needed, 7 used for simplicity)
        hour : out STD_LOGIC_VECTOR (6 downto 0); -- Output hour value: 0-24 (5bits needed, 7 used for simplicity)
        done : out STD_LOGIC -- To inform the timer finished
    );
end timer;

architecture Behavioral of timer is

signal csec_enable : std_logic;
signal clk_count : unsigned (19 downto 0); -- To count the nº of clk cycles to increment centiseconds | 20 bits needed (1 000 000 counts is 1 csec)
signal csec_count : unsigned (6 downto 0); -- To count the nº of deca seconds to increment seconds
signal sec_count : unsigned (6 downto 0); -- To count the nº of seconds to increment minutes
signal min_count : unsigned (6 downto 0); -- To count the nº of minutes to increment hours
signal hour_count : unsigned (6 downto 0); -- To count the nº of hours to increment days
signal csec_reg, sec_reg, min_reg, hour_reg : unsigned (6 downto 0);
--type state_type is (idle, count, finish);
--signal state_reg, state_next : state_type;
--signal load_values, start_timer : std_logic; -- To enable the load of the values and the start of the timer state
signal timer_complete : std_logic; -- To inform the FSM that the timer is finished

begin

    -- Process to generate csec_enable every 10ms
    process (clk, reset)
    begin
        if (reset = '1') then
            clk_count <= (others => '0');
            csec_enable <= '0';
        elsif (rising_edge(clk)) then
            if(clk_count = 999999) then -- Correct: 999999 | Put 2 for simulation
                csec_enable <= '1';
                clk_count <= (others => '0');
            else
                clk_count <= clk_count + 1;
                csec_enable <= '0';
            end if;
        end if;
    end process;

    -- Timer process: Decrements csec, sec, min and hour
    process (clk, reset)
    begin
        if (reset = '1') then
            csec_count <= (others => '0');
            sec_count <= (others => '0');
            min_count <= (others => '0');
            hour_count <= (others => '0');
            done <= '0';

        -- The timer only works if start_timer is active (FSM in count state)
        elsif (rising_edge(clk)) then

            if (start = '0') then
                -- Loads initial time to start counting
                csec_count <= unsigned(csec_ini);
                sec_count <= unsigned(sec_ini);
                min_count <= unsigned(min_ini);
                hour_count <= unsigned(hour_ini);
                done <= '0';
            end if;

           if (start = '1') then
                if (csec_enable = '1') then
                    -- Checks timer finished
                    if (csec_count = 0 and sec_count = 0 and min_count = 0 and hour_count = 0) then
                        done <= '1';
                    else

                        if (csec_count > 0) then
                            csec_count <= csec_count - 1;

                        else
                            -- csec is 0, then resets csec and decrements secs
                            csec_count <= to_unsigned(99, 7);

                            if (sec_count > 0) then
                                sec_count <= sec_count - 1;

                            else
                                -- sec is 0, then resets sec and decrements mins
                                sec_count <= to_unsigned(59, 7);

                                if (min_count > 0) then
                                    min_count <= min_count - 1;

                                else
                                    -- min is 0, then resets min and decrements hours
                                    min_count <= to_unsigned(59, 7);

                                    if (hour_count > 0) then
                                        hour_count <= hour_count - 1;

                                    end if;
                                end if;
                            end if;
                        end if;
                    end if;
                end if;
            end if;

        end if;

    end process;

csec <= std_logic_vector(csec_count);
sec <= std_logic_vector(sec_count);
min <= std_logic_vector(min_count);
hour <= std_logic_vector(hour_count);

end Behavioral;

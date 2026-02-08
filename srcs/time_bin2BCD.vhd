-------------------------------
-- Time Bin to BCD converter
------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- This module converts a set of values csec, sec, min and hour from binary to BCD
-- The values are numbers with 7 bits, and are converted in 2 BCD digits
-- It uses the module bin2BCD to convert each value when required
-- It receives 4 start pulses: one for each conversion

entity time_bin2BCD is
    Port (
       clk : in STD_LOGIC;
       reset : in STD_LOGIC;
       start_csec, start_sec, start_min, start_hour : in STD_LOGIC;
       csec_bin, sec_bin, min_bin, hour_bin : in STD_LOGIC_VECTOR (6 downto 0);
       BCD1_csec, BCD2_csec : out STD_LOGIC_VECTOR (3 downto 0);
       BCD1_sec, BCD2_sec : out STD_LOGIC_VECTOR (3 downto 0);
       BCD1_min, BCD2_min : out STD_LOGIC_VECTOR (3 downto 0);
       BCD1_hour, BCD2_hour : out STD_LOGIC_VECTOR (3 downto 0);
       ready_csec, ready_sec, ready_min, ready_hour : out STD_LOGIC;
       done_csec, done_sec, done_min, done_hour : out STD_LOGIC
    );
end time_bin2BCD;

architecture Structural of time_bin2BCD is
begin

    -----------------------------------------------------------------------------------------------
    -- Module instantiation
    -----------------------------------------------------------------------------------------------
    conv_csec2BCD: entity work.bin2BCD
    port map (
        clk => clk,
        reset => reset,
        start => start_csec,
        num => csec_bin,
        BCD1 => BCD1_csec, BCD2 => BCD2_csec,
        ready => open,
        done => done_csec
    );
    conv_sec2BCD: entity work.bin2bcd
    port map (
        clk => clk,
        reset => reset,
        start => start_sec,
        num => sec_bin,
        BCD1 => BCD1_sec, BCD2 => BCD2_sec,
        ready => open,
        done => done_sec
    );
    conv_min2BCD: entity work.bin2bcd
    port map (
        clk => clk,
        reset => reset,
        start => start_min,
        num => min_bin,
        BCD1 => BCD1_min, BCD2 => BCD2_min,
        ready => open,
        done => done_min
    );
    conv_hour2BCD: entity work.bin2bcd
    port map (
        clk => clk,
        reset => reset,
        start => start_hour,
        num => hour_bin,
        BCD1 => BCD1_hour, BCD2 => BCD2_hour,
        ready => open,
        done => done_hour
    );


end Structural;

--------------------------------------------------------
-- 7seg decoder
--------------------------------------------------------

-- This module receives a BCD digit and converts it to a 7seg

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity BCDto7seg is
    Port (
         BCD : in STD_LOGIC_VECTOR (3 downto 0); -- Input BCD digit
         seg_code : out STD_LOGIC_VECTOR (6 downto 0) -- 7seg decode number (7bits)
         );
end BCDto7seg;

architecture Behavioral of BCDto7seg is

begin

    process(BCD)
    begin

        case BCD is
            when "0000" =>
                seg_code <= "0000001"; ---0
            when "0001" =>
                seg_code <= "1001111"; ---1
            when "0010" =>
                seg_code <= "0010010"; ---2
            when "0011" =>
                seg_code <= "0000110"; ---3
            when "0100" =>
                seg_code <= "1001100"; ---4
            when "0101" =>
                seg_code <= "0100100"; ---5
            when "0110" =>
                seg_code <= "0100000"; ---6
            when "0111" =>
                seg_code <= "0001111"; ---7
            when "1000" =>
                seg_code <= "0000000"; ---8
            when "1001" =>
                seg_code <= "0000100"; ---9
            when others =>
                seg_code <= "1111111"; ---null
        end case;
    end process;

end Behavioral;


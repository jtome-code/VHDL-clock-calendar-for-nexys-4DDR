----------------------------------------------------------------------------------
-- Debouncing Module
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity debouncing is
    Port ( clk : in STD_LOGIC;
           reset: in STD_LOGIC;
           input : in STD_LOGIC;
           output : out STD_LOGIC);
end debouncing;

architecture Behavioral of debouncing is

signal count_en : std_logic := '0';
signal count: unsigned (19 downto 0) := (others => '0');
constant debounce_const : unsigned (19 downto 0) := "11110100001001000000"; -- "11110100001001000000" = 1 000 000  (00000000000000000001 for simulation)

type state_type is (s0, s1, s2, s3);
signal state_reg, state_next: state_type;

begin

-- Atualizacao de estado no ciclo de relogio
process (clk, reset)
begin
    if (reset='1') then
        state_reg <= s0; -- Condicao
    elsif (clk'event and clk='1') then
        state_reg <= state_next; -- Definimos o nosso ciclo: a cada ciclo de clock o estado vai para o state_next
    end if;
end process;

-- Condicoes de transicoes de estado
process (state_reg, input, count)
begin
    case state_reg is
        when s0 =>
            if input = '0' then
                state_next <= s0;
            else
                state_next <= s1;
            end if;
        when s1 =>
            if (count < debounce_const) then
                state_next <= s1;
            else
                state_next <= s2;
            end if;
        when s2 =>
            if input = '0' then
                state_next <= s3;
            else
                state_next <= s2;
            end if;
        when s3 =>
            if (count < debounce_const) then
                state_next <= s3;
            else
                state_next <= s0;
            end if;
    end case;
end process;

-- Tarefas dos estados
process (state_reg)
begin
    case state_reg is
        when s0 =>
            output <= '0';
            count_en <= '0';
        when s1 =>
            output <= '0';
            count_en <= '1';
        when s2 =>
            output <= '1';
            count_en <= '0';
        when s3 =>
            output <= '1';
            count_en <= '1';
     end case;
end process;

---------------------------------------------------------
-- CONTADOR SÍNCRONO
---------------------------------------------------------
process(clk, reset)
begin
    if reset = '1' then
        count <= (others => '0');

    elsif rising_edge(clk) then
        if count_en = '1' then
            if count < debounce_const then
                count <= count + 1;
            else
                count <= (others => '0');
            end if;
        else
            count <= (others => '0');   -- reset quando não está a contar
        end if;
    end if;
end process;

end architecture;


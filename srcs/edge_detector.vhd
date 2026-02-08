----------------------------------------------------------------------------------
-- Edge Detector Module
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity edge_detector is
	port(
		clk, reset: in std_logic;
		level: in std_logic;
		tick: out std_logic
		);
end edge_detector;

architecture Behavioural of edge_detector is

	type state_type is (idle, edge, one);
	signal state_reg, state_next : state_type;

begin

	-- state register

	process (clk, reset)
	begin
		if (reset='1') then
			state_reg <= idle;
		elsif (rising_edge (clk)) then
			state_reg <= state_next;
		end if;
	end process;

-- next-state / output logic

	process (state_reg,level)
	begin
		state_next <= state_reg;
		tick <= '0';
		case state_reg is
			when idle=>
				if level= '1' then
					state_next <= edge;
				end if;
			when edge =>
				tick <= '1';
				if level= '1' then
					state_next <= one;
				else
					state_next <= idle;
				end if;
			when one =>
				if level= '0' then
					state_next <= idle;
				end if;
		end case;
	end process;

end Behavioural;


-------------------------------
-- Bin to BCD converter
------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- This module converts a 16 bit binary number into a 4 digit BCD, using the double-dabble algorithm
-- Specially created to convert year values

entity conv_year2BCD is
    Port (
           clk : in STD_LOGIC;
           reset, start : in STD_LOGIC;
           num : in STD_LOGIC_VECTOR (15 downto 0);
           BCD1, BCD2, BCD3, BCD4 : out STD_LOGIC_VECTOR (3 downto 0);
           ready : out STD_LOGIC;
           done : out STD_LOGIC);
end conv_year2BCD;

architecture Behavioral of conv_year2BCD is

    -- The problem is approached with a FSM + datapath style
    -- FSM controlls the process and dataflow
    -- Datapath performs calculations
    -- _reg are registers of the data | _next are registers for the next data value
    -- Datapath registers
    signal num_reg, num_next : std_logic_vector (15 downto 0); -- std_logic_vector we dont need calcs
    signal BCD1_reg, BCD2_reg, BCD3_reg, BCD4_reg : unsigned (3 downto 0); -- unsigned to perform calcs
    signal BCD1_next, BCD2_next, BCD3_next, BCD4_next : unsigned (3 downto 0); -- unsigned to perform calcs
    -- _temp are temporary registers to perform calcs with BCD digits
    signal BCD1_temp, BCD2_temp, BCD3_temp, BCD4_temp : unsigned (3 downto 0); -- unsigned to perform calcs
    -- n are registers to count the number of shifts done
    signal n_reg, n_next : unsigned (4 downto 0); -- 5bits for 16 shifts | unsigned to perform calcs | not integer type because its not good
    -- FSM states
    -- State registers
    type state_type is (idle, shift, finish);
    signal state_reg, state_next : state_type;

begin

    -- State and Data registers behaviour
    process (clk, reset)
    begin
        if reset = '1' then
            -- Default state is idle
            state_reg <= idle;
            -- Reset all registers
            num_reg <= (others => '0');
            BCD1_reg <= (others => '0');
            BCD2_reg <= (others => '0');
            BCD3_reg <= (others => '0');
            BCD4_reg <= (others => '0');
            n_reg <= (others => '0');
        elsif (rising_edge (clk)) then
            -- On every clock cycle
            -- State goes to _next
            state_reg <= state_next;
            -- All registers take the _next value
            num_reg <= num_next;
            BCD1_reg <= BCD1_next;
            BCD2_reg <= BCD2_next;
            BCD3_reg <= BCD3_next;
            BCD4_reg <= BCD4_next;
            n_reg <= n_next;
        end if;
    end process;

    -- State control (FSM and dataflow)
    process (state_reg, start, num, num_reg, BCD1_reg, BCD2_reg, BCD3_reg, BCD4_reg, 
             BCD1_temp, BCD2_temp, BCD3_temp, BCD4_temp, n_reg)
    begin
        -- Default tasks
        state_next <= state_reg;
        ready <= '0';
        done <= '0';
        num_next <= num_reg;
        BCD1_next <= BCD1_reg;
        BCD2_next <= BCD2_reg;
        BCD3_next <= BCD3_reg;
        BCD4_next <= BCD4_reg;
        n_next <= n_reg;
        -- Next state and data transitions
        case state_reg is
            when idle =>
                ready <= '1';
                if (start = '1') then
                    state_next <= shift;
                    n_next <= to_unsigned(15, 5); -- Index starts on 15 (16 shifts)
                    BCD1_next <= (others => '0');
                    BCD2_next <= (others => '0');
                    BCD3_next <= (others => '0');
                    BCD4_next <= (others => '0');
                    num_next <= num;
                end if;
            when shift =>
                -- Here we shift all BCDs and input num left
                num_next <= num_reg(14 downto 0) & '0'; -- 5 LSB cat with 0
                BCD1_next <= BCD1_temp(2 downto 0) & num_reg(15); -- MSB cat with BCD1
                BCD2_next <= BCD2_temp(2 downto 0) & BCD1_temp(3);           
                BCD3_next <= BCD3_temp(2 downto 0) & BCD2_temp(3);
                BCD4_next <= BCD4_temp(2 downto 0) & BCD3_temp(3);   
                -- If all shifts are done (16 shifts) goes to done
                if (n_reg = 0) then
                    state_next <= finish;
                    -- We don't have to reset all signals and activate ready output because that's done on idle
                else 
                    -- Decrements shift index = one more shift done
                    n_next <= n_reg - 1;
                end if;
             when finish =>
                -- In this state done output is activated
                done <= '1';
                -- After the activation it goes to idle to reset everything
                state_next <= idle;
        end case;
    end process;

    -- Data function units (operations on data)
    -- Sums three if BCD register is greater than 4
    BCD1_temp <= BCD1_reg + 3 when BCD1_reg > 4 else
                 BCD1_reg;
    BCD2_temp <= BCD2_reg + 3 when BCD2_reg > 4 else
                 BCD2_reg;
    BCD3_temp <= BCD3_reg + 3 when BCD3_reg > 4 else
                 BCD3_reg;
    BCD4_temp <= BCD4_reg + 3 when BCD4_reg > 4 else
                 BCD4_reg;

    -- Output BCD - The outputs are the BCD registers
    BCD1 <= std_logic_vector(BCD1_reg);
    BCD2 <= std_logic_vector(BCD2_reg);
    BCD3 <= std_logic_vector(BCD3_reg);
    BCD4 <= std_logic_vector(BCD4_reg);

end Behavioral;

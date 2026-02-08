-------------------------------
-- MOD operation module
------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- This module implements an algorithm to do the modulo operation (A mod B)
-- It is implemented with an FSMD approach, without multiplications/divisions
-- The necessity of this module is the inefficiency of the mod operator
-- It is assumed that A > B
-- The algorithm is based on the article: https://arxiv.org/html/2407.12541v1

entity mod_operation is
    Port (
           clk : in STD_LOGIC;
           reset, start : in STD_LOGIC;
           A : in STD_LOGIC_VECTOR (15 downto 0); -- Divident -- 16bit
           B : in STD_LOGIC_VECTOR (15 downto 0); -- Divisor -- 16bit
           result : out STD_LOGIC_VECTOR (15 downto 0); -- Division remainder -- 16bit
           done : out STD_LOGIC);
end mod_operation;

architecture Behavioral of mod_operation is
    
    -- Bit length of operands
    constant N : integer := 16;
    
    -- The problem is approached with a FSM + datapath style
    -- FSM controlls the process and dataflow
    -- Datapath performs calculations
    -- _reg are registers of the data | _next are registers for the next data value
    
    -- Datapath registers
    signal dividend_reg, dividend_next : unsigned (15 downto 0);    -- unsigned to perform calcs
    signal divisor_reg, divisor_next : unsigned (15 downto 0);      -- unsigned to perform calcs
    
    -- _temp are temporary registers to perform calcs
    signal dividend_temp, divisor_temp : unsigned (15 downto 0); -- unsigned to perform calcs
    
    -- shift are registers to count the number of shifts done
    signal shift_reg, shift_next : unsigned (4 downto 0); -- 5bits for 16 shifts | unsigned to perform calcs
    
    -- State registers
    type state_type is (idle, align, subtract, finish_mod);
    signal state_reg, state_next : state_type;

begin

    -- State and Data registers behaviour
    process (clk, reset)
    begin
    
        if reset = '1' then
        
            -- Default state is idle
            state_reg <= idle;
            
            -- Reset all registers
            dividend_reg <= (others => '0');
            divisor_reg <= (others => '0');
            shift_reg <= (others => '0');
            
        elsif (rising_edge (clk)) then
        
            -- On every clock cycle
            -- State goes to _next
            state_reg <= state_next;
            -- All registers take the _next value
            dividend_reg <= dividend_next;
            divisor_reg <= divisor_next;
            shift_reg <= shift_next;
            
        end if;
        
    end process;

    -- State control (FSM and dataflow)
    process (state_reg, start, dividend_reg, divisor_reg, dividend_temp, divisor_temp, shift_reg)
    begin
    
        -- Default tasks
        state_next <= state_reg;
        done <= '0';
        dividend_next <= dividend_reg;
        divisor_next <= divisor_reg;
        shift_next <= shift_reg;
        
        -- Next state and data transitions
        case state_reg is
        
            when idle =>
            
                if (start = '1') then
                
                    state_next <= align;
                    shift_next <= (others => '0'); -- Shift number starts on 0
                    -- Loads A and B
                    dividend_next <= unsigned (A);
                    divisor_next <= unsigned (B);
                    
                end if;
                
            when align =>
            
                -- Here we left shift divisor until its greater than dividend
                -- Condition !divisor (N-1) to avoid divisor overflow
                -- Condition shift < N for safety
                if (divisor_reg < dividend_reg) and (divisor_reg (N-1) = '0') and (shift_reg < N) then
                
                    divisor_next <= divisor_temp(N-2 downto 0) & '0'; -- Left shift == (N-1) LSB cat with 0
                    shift_next <= shift_reg + 1;
                    
                else
                 
                    state_next <= subtract;
                    
                end if;

             when subtract =>
             
                -- Here divisor is right shifted and subtracted to dividend
                if (dividend_reg >= divisor_reg) then
                
                    dividend_next <= dividend_reg - divisor_reg;
                
                end if;
                
                divisor_next <= '0' & divisor_temp (N-1 downto 1); -- Right shift == 0 cat with  (N-1) MSB
                shift_next <= shift_reg - 1;
                
                if (shift_reg = 0) or (dividend_reg < unsigned (B)) or (shift_reg > N) then
                    
                    state_next <= finish_mod;                   
                    
                end if;
            
            when finish_mod =>
            
                -- Loads the result
                done <= '1';
                -- Goes to idle to reset everything
                state_next <= idle;
             
        end case;
    end process;

    -- Data function units (operations on data)
    result <= std_logic_vector (dividend_reg);
    dividend_temp <= dividend_reg;
    divisor_temp <= divisor_reg;

end Behavioral;

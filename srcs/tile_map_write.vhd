----------------------------------------------------------------------------------
-- Tile Map Write Module
----------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

----------------------------------------------------------------------------------
-- Description
----------------------------------------------------------------------------------
-- This module returns the ASCII char code to write in a tile map RAM
-- It receives the day value (from 0 to 6) that indicates the day of the week
-- 0 = monday, 1 = tuesday, ... , 6 = sunday
-- It also returns a write_en tick to enable the writing
-- And a tile_addr for the address of the tile map
-- Done is asserted when the write is finished
-- The goal is to integrate this module in a top module with a RAM memory
-- This RAM should represent a tile map of the screen
----------------------------------------------------------------------------------
-- 
----------------------------------------------------------------------------------

entity tile_map_write is
    port (
        clk, reset  : std_logic;
        start       : in std_logic;
        day         : in std_logic_vector (2 downto 0);
        char_code   : out std_logic_vector(6 downto 0);   -- ASCII code of character
        tile_addr   : out std_logic_vector(11 downto 0);  -- address of RAM; cat of tile_x & tile_y coordinate
        write_en    : out std_logic;
        done        : out std_logic;
    );
end tile_map_write;

architecture arch of tile_map_write is

    -- tile RAM
    signal addr_write_reg, addr_write_next  : std_logic_vector(11 downto 0);

    -- Interval of tiles to wite
    constant tile_x_initial : integer := 40;
    constant tile_x_final   : integer := 48;
    constant tile_y         : integer := 15;
    
    -- tile coordinates
    signal tile_x_reg, tile_x_next : unsigned (6 downto 0); -- 7bits - 80 horizontal tiles
    
    -- FSM States
    type state_type is (idle, write, increment, done_write);
    signal state_reg, state_next : state_type;
    
    -- week day memory
    -- wednesday is the biggest (9 chars)
    type day_type is array (0 to 8) of
                    std_logic_vector (6 downto 0);

    type week_day_type is array (0 to 6) of day_type;
    
    constant MONDAY : day_type := (
        "1001101", -- M
        "1101111", -- o
        "1101110", -- n
        "1100100", -- d
        "1100001", -- a
        "1111001", -- y
        "0100000", -- space
        "0100000", -- space
        "0100000"  -- space
    );    
    
    constant TUESDAY : day_type := (
        "1010100", -- T
        "1110101", -- u
        "1100101", -- e
        "1110011", -- s
        "1100100", -- d
        "1100001", -- a
        "1111001", -- y
        "0100000", -- space
        "0100000"  -- space
    );
    
    constant WEDNESDAY : day_type := (
        "1010111", -- W
        "1100101", -- e
        "1100100", -- d
        "1101110", -- n
        "1100101", -- e
        "1110011", -- s
        "1100100", -- d
        "1100001", -- a
        "1111001"  -- y
    );
      
     constant THURSDAY : day_type := (
        "1010100", -- T
        "1101000", -- h
        "1110101", -- u
        "1110010", -- r
        "1110011", -- s
        "1100100", -- d
        "1100001", -- a
        "1111001", -- y
        "0100000"  -- space
    );
    
    constant FRIDAY : day_type := (
        "1000110", -- F
        "1110010", -- r
        "1101001", -- i
        "1100100", -- d
        "1100001", -- a
        "1111001", -- y
        "0100000", -- space
        "0100000", -- space
        "0100000"  -- space
    );
    
     constant SATURDAY : day_type := (
        "1010011", -- S
        "1100001", -- a
        "1110100", -- t
        "1110101", -- u
        "1110010", -- r
        "1100100", -- d
        "1100001", -- a
        "1111001", -- y
        "0100000"  -- space
    );
    
    constant SUNDAY : day_type := (
        "1010011", -- S
        "1110101", -- u
        "1101110", -- n
        "1100100", -- d
        "1100001", -- a
        "1111001", -- y
        "0100000", -- space
        "0100000", -- space
        "0100000"  -- space
    );

    constant week_day : week_day_type := (
        MONDAY,
        TUESDAY,
        WEDNESDAY,
        THURSDAY,
        FRIDAY,
        SATURDAY,
        SUNDAY
    );
    
    -- NOTE: Each position of week_day is an array of 9 ASCII codes
    --       and each ASCII code is a set of 7 bits
    --       Ex.: week_day (1) = TUESDAY, and week_day (1)(1) = "u"
    
    -- day and char index
    signal day_i                         : unsigned (2 downto 0);   
    signal char_i_next, char_i_reg       : unsigned (3 downto 0); 
    signal char_code_next, char_code_reg : std_logic_vector (6 downto 0); 

begin

    day_i <= unsigned (day);

    -----------------------------------------------------------------------------------------------
    -- FSMD logic
    -----------------------------------------------------------------------------------------------
    
    -- State and Data registers behaviour
    process (clk, reset)
    begin
    
        if reset = '1' then
        
            -- Default state is idle
            state_reg <= idle;
            
            -- Reset all registers
            tile_x_reg      <= (others => '0');
            char_i_reg      <= (others => '0');
            addr_write_reg  <= (others => '0');

        elsif (rising_edge (clk)) then

            -- On every clock cycle
            -- State goes to _next
            state_reg <= state_next;
            
            -- All registers take the _next value
            tile_x_reg      <= tile_x_next;
            char_i_reg      <= char_i_next;
            addr_write_reg  <= addr_write_next;
            char_code_reg   <= char_code_next;
            
        end if;
        
    end process;
    
     -- State control (FSM and dataflow)
    process (state_reg, tile_x_reg, char_i_reg, start)
    begin
    
        -- Default tasks
        state_next <= state_reg;
        tile_x_next <= tile_x_reg;
        char_i_next <= char_i_reg;
        addr_write_next <= addr_write_reg;
        char_code_next <= char_code_reg;
        write_en <= '0';
        done <= '0';
        
        -- Next state and data transitions
        case state_reg is
        
            when idle =>
            
                if start = '1' then
                    
                    -- Starts in initial coordinates
                    tile_x_next <= to_unsigned(tile_x_initial, 7);
                    
                    -- Starts on first char
                    char_i_next <= (others => '0');
                    
                    -- Goes to write
                    state_next <= write;
                     
                end if;
            
            when write =>
                
                -- Tile address
                addr_write_next <= std_logic_vector (to_unsigned(tile_y, 5)) & std_logic_vector (tile_x_reg);
                -- ASCII Code
                char_code_next <= week_day (to_integer(day_i)) (to_integer(char_i_reg));
                
                
                -- Goes to next tile
                state_next <= increment;
                
            when increment =>
                
                -- Write enable
                    write_en <= '1';
                    
                -- Last tile condition
                if (tile_x_reg = tile_x_final) then
                
                    -- Finish write
                    state_next <= done_write;
                    
                else
                
                    -- Next tile address
                    tile_x_next <= tile_x_reg + 1;
                    -- Next char ASCII code
                    char_i_next <= char_i_reg + 1;
                    -- Write again
                    state_next <= write;
                
                end if;
                
            when done_write =>
            
                done <= '1';
                
                -- Goes to idle
                state_next <= idle;
            
        end case;
        
    end process;

tile_addr <= addr_write_reg;
char_code <= char_code_reg;

end arch;

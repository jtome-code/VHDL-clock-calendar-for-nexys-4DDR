----------------------------------------------------------------------------------
-- Tile Map Write Module
----------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tile_map is
    port (
        clk, reset          : std_logic;
        video_on            : in std_logic;
        day                 : in std_logic_vector (2 downto 0);
        day_new             : in std_logic;
        pixel_x, pixel_y    : in std_logic_vector(9 downto 0);
        text_rgb            : out std_logic_vector(2 downto 0)
    );
end tile_map;

----------------------------------------------------------------------------------
-- Description
----------------------------------------------------------------------------------
-- This module reads the RAM tile map (a map of the screen)
-- and returns the rgb of the pixel
-- It receives day value and day_new to write a new day on the tile map
-- pixel_y and _x are used to determine the value of the pixel with the tile map values
----------------------------------------------------------------------------------
-- 
----------------------------------------------------------------------------------

architecture arch of tile_map is

    -- pixel signals
    signal pix_x , pix_y : unsigned (9 downto 0 );

    -- font ROM
    signal char_addr  : std_logic_vector(6 downto 0);   -- ASCII code of character
    signal rom_addr   : std_logic_vector(10 downto 0);  -- address of font ROM; cat of char_addr & row_addr
    signal row_addr   : std_logic_vector(3 downto 0);   -- row number in a particular font pattern
    signal col_addr   : unsigned(2 downto 0);           -- column number in a particular font pattern
    signal font_word  : std_logic_vector(7 downto 0);   -- row of pixels of font pattern specified by rom_addr
    signal font_bit   : std_logic;                      -- one pixel of font_word specified by col_addr

    -- tile RAM
    signal write_en             : std_logic;
    signal addr_read, tile_addr : std_logic_vector(11 downto 0);
    signal char_code, dout      : std_logic_vector(6 downto 0);

    -- tile map
    signal done_write  : std_logic;

    -- 80-by-30 tile map
    constant MAX_X : integer := 80;
    constant MAX_Y : integer := 30;

    -- delayed pixel count
    signal pix_x1_reg, pix_y1_reg : unsigned(9 downto 0);
    signal pix_x2_reg, pix_y2_reg : unsigned(9 downto 0);

    -- object output signals
    signal font_rgb : std_logic_vector(2 downto 0);

begin

    -----------------------------------------------------------------------------------------------
    -- Module instantiation
    -----------------------------------------------------------------------------------------------
    
     -- instantiate font ROM
    font_unit : entity work.font_rom
        port map (
            clk  => clk,
            addr => rom_addr,
            data => font_word
        );

    -- instantiate dual-port tile RAM (2^12-by-7)
    tile_map_memory : entity work.dual_port_ram_sync
        generic map (
            ADDR_WIDTH => 12,
            DATA_WIDTH => 7
        )
        port map (
            clk     => clk, 
            we      => write_en,
            addr_a  => tile_addr,
            addr_b  => addr_read,
            din_a   => char_code,
            dout_a  => open,
            dout_b  => dout
        );

    -- instantiate tile map read
    tile_map_read : entity work.tile_map_read
        port map (
            clk         => clk,
            reset       => reset,
            pixel_x     => pixel_x,
            pixel_y     => pixel_y,
            addr_read   => addr_read
        ); 
        
    -- instantiate tile map write
    tile_map_write : entity work.tile_map_write
        port map (
            clk         => clk,
            reset       => reset,
            start       => day_new,
            day         => day,
            char_code   => char_code,
            tile_addr   => tile_addr,
            write_en    => write_en,
            done        => done_write
        );    

    -- unsigned pixel signals
    pix_x <= unsigned (pixel_x);
    pix_y <= unsigned (pixel_y);

    -- registers
    process (clk)
    begin
        if rising_edge(clk) then
    
            -- 1-clock delay
            pix_x1_reg <= unsigned(pixel_x); 
            pix_x2_reg <= pix_x1_reg;

            -- 2-clock delay
            pix_y1_reg <= unsigned(pixel_y);
            pix_y2_reg <= pix_y1_reg;
            
        end if;
    end process;

    -- char address - tile_map reading
    char_addr <= dout;

    -- font ROM
    row_addr <= pixel_y(3 downto 0);
    rom_addr <= char_addr & row_addr;

    -- use delayed coordinate to select a bit
    col_addr <= pix_x2_reg(2 downto 0);
    -- "not" needed to reverse the order of col_addr: screen increases to the right
    font_bit <= font_word(to_integer(not col_addr));

    -- object signals
    -- green over black
    font_rgb <= "010" when font_bit = '1' else "000";


    -- rgb multiplexing circuit
    process (video_on, font_rgb)
    begin
        if video_on = '0' then
            text_rgb <= "000"; -- blank
        else
            text_rgb <= font_rgb;
        end if;
    end process;

end arch;

----------------------------------------------------------------------------------
-- Tile Map Write Module
----------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tile_map_read is
    port (
        clk, reset  : std_logic;
        pixel_x, pixel_y     : in std_logic_vector(9 downto 0);
        addr_read       : out std_logic_vector(11 downto 0)
    );
end tile_map_read;

----------------------------------------------------------------------------------
-- Description
----------------------------------------------------------------------------------
-- This module returns the address to be read from the tile map
-- It receives pixel_x and pixel_y and forms the tile location from that
-- The goal is to integrate this module in a top module with a RAM memory
-- This RAM should represent a tile map of the screen
----------------------------------------------------------------------------------
-- 
----------------------------------------------------------------------------------

architecture arch of tile_map_read is

    -- pixel signals
    signal pix_x , pix_y : unsigned (9 downto 0 );

    -- tile location
    signal tile_x : std_logic_vector (6 downto 0);
    signal tile_y : std_logic_vector (4 downto 0);

begin

    -- current tile coordinates
    tile_x <= pixel_x (9 downto 3);
    tile_y <= pixel_y (8 downto 4);

    -- tile RAM read
    addr_read    <= tile_y & tile_x;

end arch;

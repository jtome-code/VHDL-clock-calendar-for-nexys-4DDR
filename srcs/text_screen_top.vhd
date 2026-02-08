----------------------------------------------------------------------------------
-- Text Screen Module
----------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

entity text_screen_top is
    port (
        clk, reset      : in std_logic;
        day             : in std_logic_vector (2 downto 0);
        day_new         : in std_logic;
        hsync, vsync    : out std_logic;
        rgb             : out std_logic_vector(2 downto 0)
    );
end text_screen_top;

----------------------------------------------------------------------------------
-- Description
----------------------------------------------------------------------------------
-- This module writes the day on the screen and does the vga driving
----------------------------------------------------------------------------------
-- 
----------------------------------------------------------------------------------

architecture arch of text_screen_top is

    -- pixel coordinates
    signal pixel_x, pixel_y : std_logic_vector(9 downto 0);

    -- VGA controller signals
    signal video_on, pixel_tick : std_logic;

    -- RGB buffer
    signal rgb_reg, rgb_next : std_logic_vector(2 downto 0);
    
    -- tile map

begin

    -----------------------------------------------------------------------------------------------
    -- Module instantiation
    -----------------------------------------------------------------------------------------------
    
    -- instantiate VGA sync circuit
    vga_sync_unit : entity work.vga_sync
        port map (
            clk       => clk,
            reset     => reset,
            hsync     => hsync,
            vsync     => vsync,
            video_on  => video_on,
            p_tick    => pixel_tick,
            pixel_x   => pixel_x,
            pixel_y   => pixel_y
        );

    -- instantiate full-screen text generator
    tile_map : entity work.tile_map
        port map (
            clk       => clk,
            reset     => reset,
            video_on  => video_on,
            day       => day,
            day_new   => day_new,
            pixel_x   => pixel_x,
            pixel_y   => pixel_y,
            text_rgb  => rgb_next
        );

    -- RGB buffer process
    process (clk)
    begin
        if rising_edge(clk) then
            if pixel_tick = '1' then
                rgb_reg <= rgb_next;
            end if;
        end if;
    end process;

    rgb <= rgb_reg;

end arch;

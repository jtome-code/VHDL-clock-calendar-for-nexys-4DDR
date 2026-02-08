----------------------------------------------------------------------------------
-- Main Top Module
----------------------------------------------------------------------------------

-- This top module integrates all modules to produce a fully functional clock and calendar with features

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity main is
    Port ( 
        clk             : in STD_LOGIC;
        reset           : in STD_LOGIC;
        set             : in STD_LOGIC;
        up              : in STD_LOGIC;
        down            : in STD_LOGIC;
        left            : in STD_LOGIC;
        right           : in STD_LOGIC;
        on_off          : in STD_LOGIC;
        mode            : in STD_LOGIC_VECTOR (2 downto 0);
        display_vector  : out STD_LOGIC_VECTOR (7 downto 0);
        seg7_code       : out STD_LOGIC_VECTOR (6 downto 0);
        rgb             : out STD_LOGIC_VECTOR (2 downto 0);
        hsync           : out STD_LOGIC;
        vsync           : out STD_LOGIC
    );
end main;

architecture Structural of main is

----------------------------------------------------------------------------------
-- VGA Driver Module Signals
----------------------------------------------------------------------------------
signal week_day : std_logic_vector (2 downto 0);
signal day_new : std_logic;

----------------------------------------------------------------------------------
-- 7seg Driver Module Signals
----------------------------------------------------------------------------------
signal mux_BCD1, mux_BCD2, mux_BCD3, mux_BCD4 : std_logic_vector(3 downto 0); -- Input BCD Digits
signal mux_BCD5, mux_BCD6, mux_BCD7, mux_BCD8 : std_logic_vector(3 downto 0); -- Input BCD Digits
signal BCD_out : std_logic_vector (3 downto 0); -- BCD digit to be displayed

----------------------------------------------------------------------------------
-- BCD Converter Module Signals
----------------------------------------------------------------------------------
signal csec, sec, min, hour : std_logic_vector (6 downto 0); -- Binary values to send to BCD converter
signal day, month : std_logic_vector (6 downto 0); -- Binary values to send to BCD converter
signal year : std_logic_vector (15 downto 0); -- Binary values to send to BCD converter
signal convert : std_logic; -- Inputs to order new conversion
signal clk_count : unsigned (25 downto 0); -- To count the nº of clk cycles to generate BCD convert
signal ready_csec, ready_sec, ready_min, ready_hour : std_logic; -- From time to BCD converter
signal ready_day, ready_month, ready_year : std_logic; -- From time to BCD converter
signal BCD1_csec, BCD2_csec, BCD1_sec, BCD2_sec, BCD1_min, BCD2_min, BCD1_hour, BCD2_hour : std_logic_vector (3 downto 0); -- Outputs of BCD converter
signal BCD1_day, BCD2_day, BCD1_month, BCD2_month : std_logic_vector (3 downto 0); -- Outputs of BCD converter
signal BCD1_year, BCD2_year, BCD3_year, BCD4_year : std_logic_vector (3 downto 0); -- Outputs of BCD converter
signal done_csec, done_sec, done_min, done_hour : std_logic; -- From time to BCD converter
signal done_day, done_month, done_year : std_logic; -- From time to BCD converter

----------------------------------------------------------------------------------
-- Clock Module Signals
----------------------------------------------------------------------------------
signal clock_on_off : std_logic; -- To turn clock on and off
signal csec_ini_clock, sec_ini_clock, min_ini_clock, hour_ini_clock : std_logic_vector (6 downto 0) := (others => '0'); -- Clock module initial values
signal day_ini_clock, month_ini_clock   : std_logic_vector(6 downto 0) := (others => '0'); -- Clock module initial values
signal year_ini_clock  : std_logic_vector(15 downto 0) := (others => '0'); -- Clock module initial values
signal clock_new_vals : std_logic; -- To inform the clock there are new initial values
signal csec_clock, sec_clock, min_clock, hour_clock : std_logic_vector (6 downto 0); -- Outputs of clock module
signal day_clock, month_clock   : std_logic_vector(6 downto 0); -- Outputs of clock module
signal year_clock  : std_logic_vector(15 downto 0); -- Outputs of clock module
signal day_new_clock : std_logic; -- Outputs of clock module
signal week_day_clock : std_logic_vector (2 downto 0); -- Outputs of clock module

----------------------------------------------------------------------------------
-- Time Configuration Module Signals
----------------------------------------------------------------------------------
signal time_config_on_off : std_logic; -- To enable configuration mode
signal csec_ini_config, sec_ini_config, min_ini_config, hour_ini_config : std_logic_vector (6 downto 0) := (others => '0'); -- Clock module initial values
signal csec_config, sec_config, min_config, hour_config : std_logic_vector (6 downto 0); -- Outputs of time_config module
signal done_time_config : std_logic; -- Output to inform configuration is done

----------------------------------------------------------------------------------
-- Date Configuration Module Signals
----------------------------------------------------------------------------------
signal date_config_on_off : std_logic; -- To enable configuration mode
signal day_config, month_config : std_logic_vector (6 downto 0); -- Outputs of date_config module
signal year_config : std_logic_vector (15 downto 0); -- Outputs of date_config module
signal done_date_config : std_logic; -- Output to inform configuration is done
signal day_new_date_config : std_logic; -- Output to inform new day
signal week_day_date_config : std_logic_vector (2 downto 0); -- Output of new week_day

----------------------------------------------------------------------------------
-- Timer Module Signals
----------------------------------------------------------------------------------
signal timer_on_off : std_logic; -- To enable timer mode
--signal conv_csec_timer, conv_sec_timer, conv_min_timer, conv_hour_timer : std_logic; -- Outputs to inform BCD converter there are new vals to be converted
signal csec_timer, sec_timer, min_timer, hour_timer : std_logic_vector (6 downto 0); -- Outputs of timer module
signal done_timer : std_logic; -- Output to inform timer is finished

----------------------------------------------------------------------------------
-- Stop Watch Module Signals
----------------------------------------------------------------------------------
signal stop_watch_on_off : std_logic; -- To enable timer mode
signal csec_stop_watch, sec_stop_watch, min_stop_watch, hour_stop_watch : std_logic_vector (6 downto 0); -- Outputs of stop_watch module

begin

    -----------------------------------------------------------------------------------------------
    -- Module instantiation
    -----------------------------------------------------------------------------------------------
    day_VGA: entity work.text_screen_top
    port map (
        -- Inputs
        clk => clk,
        reset => reset,
        day => week_day,
        day_new => day_new,
        -- Outputs
        hsync => hsync, 
        vsync => vsync,
        rgb   => rgb
    );
    conv_time2BCD: entity work.time_bin2BCD
    port map (
        -- Inputs
        clk => clk,
        reset => reset,
        start_csec => convert, start_sec => convert, start_min => convert, start_hour => convert,
        csec_bin => csec, sec_bin => sec, min_bin => min, hour_bin => hour,
        -- Outputs
        BCD1_csec => BCD1_csec, BCD2_csec => BCD2_csec,
        BCD1_sec => BCD1_sec, BCD2_sec => BCD2_sec,
        BCD1_min => BCD1_min, BCD2_min => BCD2_min,
        BCD1_hour => BCD1_hour, BCD2_hour => BCD2_hour,
        ready_csec => ready_csec, ready_sec => ready_sec, ready_min => ready_min, ready_hour => ready_hour,
        done_csec => done_csec, done_sec => done_sec, done_min => done_min, done_hour => done_hour
    );
    conv_date2BCD: entity work.date_bin2BCD
    port map (
        -- Inputs
        clk => clk,
        reset => reset,
        start_day => convert, start_month => convert, start_year => convert,
        day_bin => day, month_bin => month, year_bin => year,
        -- Outputs
        BCD1_day => BCD1_day, BCD2_day => BCD2_day,
        BCD1_month => BCD1_month, BCD2_month => BCD2_month,
        BCD1_year => BCD1_year, BCD2_year => BCD2_year, BCD3_year => BCD3_year, BCD4_year => BCD4_year,
        ready_day => ready_day, ready_month => ready_month, ready_year => ready_year,
        done_day => done_day, done_month => done_month, done_year => done_year
    );
    show_Display: entity work.seg7_Driver
    port map (
        -- Inputs
        clk => clk,
        reset => reset,
        start => on_off,
        BCD1 => mux_BCD1, BCD2 => mux_BCD2, 
        BCD3 => mux_BCD3, BCD4 => mux_BCD4, 
        BCD5 => mux_BCD5, BCD6 => mux_BCD6, 
        BCD7 => mux_BCD7, BCD8 => mux_BCD8,
        -- Outputs
        out_BCD => BCD_out,
        out_Display => display_vector
    );
    decoder_7seg: entity work.BCDto7seg
    port map (
        -- Inputs
        BCD => BCD_out,
        -- Outputs
        seg_code => seg7_code
    );
    
    -- Clock Mode
    clock: entity work.clock
    port map (
        -- Inputs
        clk => clk,
        reset => reset,
        start => clock_on_off,
        ini_new => clock_new_vals,
        csec_ini => csec_ini_clock, sec_ini => sec_ini_clock, min_ini => min_ini_clock, hour_ini => hour_ini_clock,
        day_ini => day_ini_clock, month_ini => month_ini_clock, year_ini => year_ini_clock,
        -- Outputs
        csec => csec_clock, sec => sec_clock, min => min_clock, hour => hour_clock,
        day => day_clock, month => month_clock, year => year_clock,
        week_day => week_day_clock, 
        new_day => day_new_clock
    );
    
    -- Timer Mode
    timer: entity work.timer_complete
    port map (
        -- Inputs
        clk => clk,
        reset => reset,
        start => timer_on_off,
        -- Buttons
        up => up, down => down, left => left, right => right, set => set,
        -- Outputs
        csec => csec_timer, sec => sec_timer, min => min_timer, hour => hour_timer,
        done => done_timer
    );
    
    -- Time Configuration Mode
    time_config : entity work.time_config
    port map (
        -- Inputs
        clk => clk,
        reset => reset,
        start => time_config_on_off,
        csec_ini => csec_ini_config, sec_ini => sec_ini_config, min_ini => min_ini_config, hour_ini => hour_ini_config,
        -- Buttons
        up => up, down => down, left => left, right => right, set => set,
        -- Outputs
        csec => csec_config, sec => sec_config, min => min_config, hour => hour_config,
        done => done_time_config 
    );
    
    -- Date Configuration Mode
    date_config : entity work.date_config
    port map (
        -- Inputs
        clk => clk,
        reset => reset,
        start => date_config_on_off,
        -- Buttons
        up => up, down => down, left => left, right => right, set => set,
        -- Outputs
        year => year_config, month => month_config, day => day_config,
        done => done_date_config,
        week_day => week_day_date_config, 
        new_day => day_new_date_config
    );
    
    -- Stop Watch Mode
    stop_watch: entity work.stop_watch
    port map (
        -- Inputs
        clk => clk,
        reset => reset,
        start => stop_watch_on_off,
        set => set,
        restart => down,
        -- Outputs
        csec => csec_stop_watch, sec => sec_stop_watch, min => min_stop_watch, hour => hour_stop_watch
    );
    
    -- Process to generate convert enable every 1ms
    process (clk, reset)
    begin
        if (reset = '1') then
            clk_count <= (others => '0');
            convert <= '0';
        elsif (rising_edge(clk)) then
            if(clk_count = 99999) then
                convert <= '1';
                clk_count <= (others => '0');
            else
                clk_count <= clk_count + 1;
                convert <= '0';
            end if;
        end if;
    end process;
    
    -- Mode selection process
    -- This process defines what values should be displayed to the user
    -- For each mode there is one path to csec, sec, min, hour, wich are the values to be displayed
    process (clk, reset)
    begin
    
        if reset = '1' then
            
                csec <= (others => '0');
                sec <= (others => '0');
                min <= (others => '0');
                hour <= (others => '0');
                day <= (others => '0');
                month <= (others => '0');
                year <= (others => '0');
                                
                csec_ini_clock <= (others => '0');
                sec_ini_clock  <= (others => '0');
                min_ini_clock  <= (others => '0');
                hour_ini_clock <= (others => '0');               
                day_ini_clock <= std_logic_vector(to_unsigned(3, 7));
                month_ini_clock <= std_logic_vector(to_unsigned(1, 7)); 
                year_ini_clock <= std_logic_vector(to_unsigned(2000, 16));
                
                csec_ini_config <= (others => '0');
                sec_ini_config  <= (others => '0');
                min_ini_config  <= (others => '0');
                hour_ini_config <= (others => '0');  
                
                time_config_on_off <= '0';
                date_config_on_off <= '0';
                timer_on_off <= '0';
                clock_on_off <= '0';
                stop_watch_on_off <= '0';
                
        elsif rising_edge(clk) then
    
            -- Clock values by default
            csec <= csec_clock;
            sec <= sec_clock;
            min <= min_clock;
            hour <= hour_clock;
            day <= day_clock;
            month <= month_clock;
            year <= year_clock;
            
            time_config_on_off <= '0';
            date_config_on_off <= '0';
            timer_on_off <= '0';
            clock_on_off <= '0';
            stop_watch_on_off <= '0';
            clock_new_vals <= '0';
            
            -- Clock on
            if (on_off = '1') then     
                 
                -- Clock module always on
                clock_on_off <= '1';
                
                -- Shows clock week day on screen by default
                week_day <= week_day_clock;
                day_new <= day_new_clock;
                
                case mode is   
                                
                    when "001" => -- Time Configuration mode
                        
                        -- Turns on time config module 
                        time_config_on_off <= '1';
                        
                        -- Sends initial values
                        csec_ini_config <= csec_clock;
                        sec_ini_config  <= sec_clock;
                        min_ini_config  <= min_clock;
                        hour_ini_config <= hour_clock;  
                        
                        -- Sends config outputs
                        csec <= csec_config;
                        sec <= sec_config;
                        min <= min_config;
                        hour <= hour_config;
                        
                        -- Shows time values on displays
                        mux_BCD1 <= BCD1_csec;  mux_BCD2 <= BCD2_csec;
                        mux_BCD3 <= BCD1_sec;   mux_BCD4 <= BCD2_sec;
                        mux_BCD5 <= BCD1_min;   mux_BCD6 <= BCD2_min;
                        mux_BCD7 <= BCD1_hour;  mux_BCD8 <= BCD2_hour;
                        
                        if done_time_config = '1' then -- Configuration finished
                        
                            -- Date values remain the same
                            year_ini_clock <= year_clock;
                            month_ini_clock  <= month_clock;
                            day_ini_clock  <= day_clock;
                            
                            -- New time values
                            csec_ini_clock <= csec_config;
                            sec_ini_clock  <= sec_config;
                            min_ini_clock  <= min_config;
                            hour_ini_clock <= hour_config;
                            
                            clock_new_vals <= '1'; -- 1 cycle pulse
                            
                        end if;
                    
                    when "010" => -- Timer mode
                        
                        -- Turns on timer module
                        timer_on_off <= '1';
                        
                        -- Shows time values on displays
                        mux_BCD1 <= BCD1_csec;  mux_BCD2 <= BCD2_csec;
                        mux_BCD3 <= BCD1_sec;   mux_BCD4 <= BCD2_sec;
                        mux_BCD5 <= BCD1_min;   mux_BCD6 <= BCD2_min;
                        mux_BCD7 <= BCD1_hour;  mux_BCD8 <= BCD2_hour;
                        
                        -- Sends timer outputs to displays
                        csec <= csec_timer;
                        sec <= sec_timer;
                        min <= min_timer;
                        hour <= hour_timer;
                    
                    when "011" => -- Stop Watch mode
                        
                        -- Turns on Stop Watch module
                        stop_watch_on_off <= '1';
                        
                        -- Shows time values on displays
                        mux_BCD1 <= BCD1_csec;  mux_BCD2 <= BCD2_csec;
                        mux_BCD3 <= BCD1_sec;   mux_BCD4 <= BCD2_sec;
                        mux_BCD5 <= BCD1_min;   mux_BCD6 <= BCD2_min;
                        mux_BCD7 <= BCD1_hour;  mux_BCD8 <= BCD2_hour;
                        
                        -- Sends Stop Watch outputs to displays
                        csec <= csec_stop_watch;
                        sec <= sec_stop_watch;
                        min <= min_stop_watch;
                        hour <= hour_stop_watch;
                        
                    when "100" => -- Show date mode
                        
                        -- Shows date values on displays
                        mux_BCD1 <= BCD1_year;  mux_BCD2 <= BCD2_year;
                        mux_BCD3 <= BCD3_year;  mux_BCD4 <= BCD4_year;
                        mux_BCD5 <= BCD1_month; mux_BCD6 <= BCD2_month;
                        mux_BCD7 <= BCD1_day;   mux_BCD8 <= BCD2_day; 
                        
                    when "110" => -- Date Configuration mode
                        
                        -- Turns on date config module 
                        date_config_on_off <= '1';
                        
                        -- Sends date config outputs
                        day <= day_config;
                        month <= month_config;
                        year <= year_config;
                        
                        -- Shows date values on displays
                        mux_BCD1 <= BCD1_year;  mux_BCD2 <= BCD2_year;
                        mux_BCD3 <= BCD3_year;  mux_BCD4 <= BCD4_year;
                        mux_BCD5 <= BCD1_month; mux_BCD6 <= BCD2_month;
                        mux_BCD7 <= BCD1_day;   mux_BCD8 <= BCD2_day;
                        
                        -- Shows week day on screen
                        week_day <= week_day_date_config;
                        day_new <= day_new_date_config; 
                        
                        if done_date_config = '1' then -- Configuration finished
                            
                            -- Time values remain the same
                            csec_ini_clock <= csec_clock;
                            sec_ini_clock  <= sec_clock;
                            min_ini_clock  <= min_clock;
                            hour_ini_clock <= hour_clock;
                            
                            -- New date values
                            year_ini_clock <= year_config;
                            month_ini_clock  <= month_config;
                            day_ini_clock  <= day_config;
                            
                            clock_new_vals <= '1'; -- 1 cycle pulse
                            
                        end if;
                    
                    when others => -- Clock mode by default
         
                        -- Shows time values on displays
                        mux_BCD1 <= BCD1_csec;  mux_BCD2 <= BCD2_csec;
                        mux_BCD3 <= BCD1_sec;   mux_BCD4 <= BCD2_sec;
                        mux_BCD5 <= BCD1_min;   mux_BCD6 <= BCD2_min;
                        mux_BCD7 <= BCD1_hour;  mux_BCD8 <= BCD2_hour;
                                 
                    end case;
                end if;
            end if;  
    end process;

end Structural;

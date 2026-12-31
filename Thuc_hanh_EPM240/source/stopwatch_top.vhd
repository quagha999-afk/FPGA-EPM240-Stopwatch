
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity stopwatch_top is

    generic (
        CLK_HZ      : positive := 50000000;
        DEBOUNCE_MS : positive := 20;
        ACTIVE_LOW  : boolean := true;
        SCAN_HZ     : positive := 1000
    );

    port (
        clk : in STD_LOGIC;
        rst : in STD_LOGIC;

        -- 4 nut nhan
        btn_start_raw : in STD_LOGIC;
        btn_mode_raw  : in STD_LOGIC;
        btn_min_raw   : in STD_LOGIC;
        btn_sec_raw   : in STD_LOGIC;

        -- LED 7 doan
        seg : out STD_LOGIC_VECTOR(7 downto 0);
        digit_en : out STD_LOGIC_VECTOR(3 downto 0);

        -- Dau hai cham
        colon : out STD_LOGIC;

        -- Tin hieu kiem tra
        running : out STD_LOGIC;
        mode_up : out STD_LOGIC
    );

end stopwatch_top;


architecture Structural of stopwatch_top is

    signal tick_1s_internal : STD_LOGIC;

    signal start_pulse_internal : STD_LOGIC;
    signal mode_pulse_internal  : STD_LOGIC;
    signal set_min_internal     : STD_LOGIC;
    signal set_sec_internal     : STD_LOGIC;

    signal min_tens_internal :
        STD_LOGIC_VECTOR(3 downto 0);

    signal min_units_internal :
        STD_LOGIC_VECTOR(3 downto 0);

    signal sec_tens_internal :
        STD_LOGIC_VECTOR(3 downto 0);

    signal sec_units_internal :
        STD_LOGIC_VECTOR(3 downto 0);


begin

    ------------------------------------------------
    -- MODULE 1: TIMEBASE
    ------------------------------------------------

    U_TIMEBASE : entity work.timebase

        generic map (
            CLK_HZ => CLK_HZ
        )

        port map (
            clk => clk,
            rst => rst,
            tick_1s => tick_1s_internal
        );


    ------------------------------------------------
    -- MODULE 2: BUTTONS
    ------------------------------------------------

    U_BUTTONS : entity work.buttons

        generic map (
            CLK_HZ => CLK_HZ,
            DEBOUNCE_MS => DEBOUNCE_MS,
            ACTIVE_LOW => ACTIVE_LOW
        )

        port map (
            clk => clk,
            rst => rst,

            btn_start_raw => btn_start_raw,
            btn_mode_raw => btn_mode_raw,
            btn_min_raw => btn_min_raw,
            btn_sec_raw => btn_sec_raw,

            start_pulse => start_pulse_internal,
            mode_pulse => mode_pulse_internal,
            set_min_pulse => set_min_internal,
            set_sec_pulse => set_sec_internal
        );


    ------------------------------------------------
    -- MODULE 3: STOPWATCH CORE
    ------------------------------------------------

    U_CORE : entity work.stopwatch_core

        port map (
            clk => clk,
            rst => rst,

            tick_1s => tick_1s_internal,

            start_pulse => start_pulse_internal,
            mode_pulse => mode_pulse_internal,
            set_min_pulse => set_min_internal,
            set_sec_pulse => set_sec_internal,

            min_tens => min_tens_internal,
            min_units => min_units_internal,
            sec_tens => sec_tens_internal,
            sec_units => sec_units_internal,

            running => running,
            mode_up => mode_up
        );


    ------------------------------------------------
    -- MODULE 4: SEVEN SEGMENT DRIVER
    ------------------------------------------------

    U_DISPLAY : entity work.sevenseg_driver

        generic map (
            CLK_HZ => CLK_HZ,
            SCAN_HZ => SCAN_HZ
        )

        port map (
            clk => clk,
            rst => rst,

            min_tens => min_tens_internal,
            min_units => min_units_internal,
            sec_tens => sec_tens_internal,
            sec_units => sec_units_internal,

            seg => seg,
            digit_en => digit_en,
            colon => colon
        );


end Structural;

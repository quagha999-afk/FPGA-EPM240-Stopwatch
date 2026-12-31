
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity stopwatch_hw is

    port (
        clk : in STD_LOGIC;

        -- 5 NUT NHAN
        btn_start_raw : in STD_LOGIC;
        btn_mode_raw  : in STD_LOGIC;
        btn_min_raw   : in STD_LOGIC;
        btn_sec_raw   : in STD_LOGIC;
        btn_reset_raw : in STD_LOGIC;

        -- LED 5461BS-1
        seg : out STD_LOGIC_VECTOR(7 downto 0);
        digit_en : out STD_LOGIC_VECTOR(3 downto 0)
    );

end stopwatch_hw;


architecture Structural of stopwatch_hw is

    -- CHI SU DUNG 1 THANH GHI RESET
    signal reset_ready : STD_LOGIC := '0';

    signal rst_internal : STD_LOGIC;

begin

    ------------------------------------------------
    -- 1. RESET KHI KHOI DONG VA NHAN NUT
    ------------------------------------------------

    process(clk, btn_reset_raw)

    begin

        if btn_reset_raw = '0' then

            reset_ready <= '0';

        elsif rising_edge(clk) then

            reset_ready <= '1';

        end if;

    end process;


    rst_internal <= not reset_ready;


    ------------------------------------------------
    -- 2. KET NOI HE THONG DONG HO
    ------------------------------------------------

    DUT : entity work.stopwatch_top

        generic map (

            CLK_HZ => 50000000,
            DEBOUNCE_MS => 20,
            ACTIVE_LOW => true,
            SCAN_HZ => 1000

        )

        port map (

            clk => clk,
            rst => rst_internal,

            btn_start_raw => btn_start_raw,
            btn_mode_raw => btn_mode_raw,
            btn_min_raw => btn_min_raw,
            btn_sec_raw => btn_sec_raw,

            seg => seg,
            digit_en => digit_en,

            colon => open,
            running => open,
            mode_up => open

        );

end Structural;

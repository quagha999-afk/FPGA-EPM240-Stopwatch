
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity button_debounce is

    generic (
        CLK_HZ       : positive := 50000000;
        DEBOUNCE_MS  : positive := 20;
        ACTIVE_LOW   : boolean := true
    );

    port (
        clk           : in  STD_LOGIC;
        rst           : in  STD_LOGIC;

        btn_raw       : in  STD_LOGIC;

        press_pulse   : out STD_LOGIC;
        pressed_state : out STD_LOGIC
    );

end button_debounce;


architecture Behavioral of button_debounce is

    constant SAMPLE_DIV : positive := CLK_HZ / 1000;

    signal sample_count :
        integer range 0 to SAMPLE_DIV - 1 := 0;

    signal debounce_count :
        integer range 0 to DEBOUNCE_MS - 1 := 0;

    signal btn_active : STD_LOGIC;

    signal btn_meta : STD_LOGIC := '0';
    signal btn_sync : STD_LOGIC := '0';

    signal stable_pressed : STD_LOGIC := '0';

begin

    -- CHUYEN DOI MUC LOGIC NUT NHAN

    btn_active <= not btn_raw
                  when ACTIVE_LOW
                  else btn_raw;


    -- DONG BO VA CHONG DOI

    process(clk)

    begin

        if rising_edge(clk) then

            if rst = '1' then

                btn_meta <= '0';
                btn_sync <= '0';

                stable_pressed <= '0';

                sample_count <= 0;
                debounce_count <= 0;

                press_pulse <= '0';

            else

                -- BO DONG BO 2 TANG

                btn_meta <= btn_active;
                btn_sync <= btn_meta;

                -- MAC DINH KHONG CO XUNG NHAN

                press_pulse <= '0';


                -- LAY MAU MOI 1 ms

                if sample_count = SAMPLE_DIV - 1 then

                    sample_count <= 0;


                    -- KIEM TRA TRANG THAI NUT

                    if btn_sync = stable_pressed then

                        debounce_count <= 0;

                    else

                        if debounce_count =
                           DEBOUNCE_MS - 1 then

                            stable_pressed <= btn_sync;

                            debounce_count <= 0;


                            -- CHI TAO XUNG KHI NHAN

                            if btn_sync = '1' then

                                press_pulse <= '1';

                            end if;

                        else

                            debounce_count <=
                                debounce_count + 1;

                        end if;

                    end if;

                else

                    sample_count <= sample_count + 1;

                end if;

            end if;

        end if;

    end process;


    pressed_state <= stable_pressed;

end Behavioral;

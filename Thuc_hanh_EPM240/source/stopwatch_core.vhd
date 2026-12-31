
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity stopwatch_core is
    port (
        clk           : in  STD_LOGIC;
        rst           : in  STD_LOGIC;

        tick_1s       : in  STD_LOGIC;

        start_pulse   : in  STD_LOGIC;
        mode_pulse    : in  STD_LOGIC;
        set_min_pulse : in  STD_LOGIC;
        set_sec_pulse : in  STD_LOGIC;

        min_tens      : out STD_LOGIC_VECTOR(3 downto 0);
        min_units     : out STD_LOGIC_VECTOR(3 downto 0);
        sec_tens      : out STD_LOGIC_VECTOR(3 downto 0);
        sec_units     : out STD_LOGIC_VECTOR(3 downto 0);

        running       : out STD_LOGIC;
        mode_up       : out STD_LOGIC
    );
end stopwatch_core;


architecture Behavioral of stopwatch_core is

    -- LUU TRUC TIEP 4 CHU SO BCD

    signal mt : INTEGER range 0 to 9 := 0;
    signal mu : INTEGER range 0 to 9 := 0;

    signal st : INTEGER range 0 to 5 := 0;
    signal su : INTEGER range 0 to 9 := 0;

    signal running_reg : STD_LOGIC := '0';
    signal mode_up_reg : STD_LOGIC := '1';

begin

    process(clk)

    begin

        if rising_edge(clk) then

            if rst = '1' then

                mt <= 0;
                mu <= 0;
                st <= 0;
                su <= 0;

                running_reg <= '0';
                mode_up_reg <= '1';

            else

                -- START / STOP

                if start_pulse = '1' then

                    if running_reg = '1' then

                        running_reg <= '0';

                    elsif mode_up_reg = '1' or
                          mt /= 0 or mu /= 0 or
                          st /= 0 or su /= 0 then

                        running_reg <= '1';

                    end if;


                -- CAI DAT KHI DONG HO DUNG

                elsif running_reg = '0' then

                    if mode_pulse = '1' then

                        mode_up_reg <= not mode_up_reg;


                    -- TANG PHUT

                    elsif set_min_pulse = '1' then

                        if mu = 9 then

                            mu <= 0;

                            if mt = 9 then
                                mt <= 0;
                            else
                                mt <= mt + 1;
                            end if;

                        else

                            mu <= mu + 1;

                        end if;


                    -- TANG GIAY

                    elsif set_sec_pulse = '1' then

                        if su = 9 then

                            su <= 0;

                            if st = 5 then
                                st <= 0;
                            else
                                st <= st + 1;
                            end if;

                        else

                            su <= su + 1;

                        end if;

                    end if;


                -- BO DEM THOI GIAN

                elsif tick_1s = '1' then

                    -- DEM TIEN

                    if mode_up_reg = '1' then

                        -- DUNG TAI 99:59

                        if mt = 9 and mu = 9 and
                           st = 5 and su = 9 then

                            running_reg <= '0';

                        else

                            if su < 9 then

                                su <= su + 1;

                            else

                                su <= 0;

                                if st < 5 then

                                    st <= st + 1;

                                else

                                    st <= 0;

                                    if mu < 9 then

                                        mu <= mu + 1;

                                    else

                                        mu <= 0;
                                        mt <= mt + 1;

                                    end if;

                                end if;

                            end if;

                        end if;


                    -- DEM LUI

                    else

                        if mt = 0 and mu = 0 and
                           st = 0 and su = 0 then

                            running_reg <= '0';

                        else

                            -- PHAT HIEN GIAY CUOI

                            if mt = 0 and mu = 0 and
                               st = 0 and su = 1 then

                                running_reg <= '0';

                            end if;


                            if su > 0 then

                                su <= su - 1;

                            else

                                su <= 9;

                                if st > 0 then

                                    st <= st - 1;

                                else

                                    st <= 5;

                                    if mu > 0 then

                                        mu <= mu - 1;

                                    else

                                        mu <= 9;
                                        mt <= mt - 1;

                                    end if;

                                end if;

                            end if;

                        end if;

                    end if;

                end if;

            end if;

        end if;

    end process;


    -- XUAT BCD TRUC TIEP

    min_tens <= std_logic_vector(to_unsigned(mt, 4));
    min_units <= std_logic_vector(to_unsigned(mu, 4));

    sec_tens <= std_logic_vector(to_unsigned(st, 4));
    sec_units <= std_logic_vector(to_unsigned(su, 4));

    running <= running_reg;
    mode_up <= mode_up_reg;

end Behavioral;

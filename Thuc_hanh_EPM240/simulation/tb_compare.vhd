library ieee;
use ieee.std_logic_1164.all;
entity tb_compare is
end entity;
architecture sim of tb_compare is
  signal clk, rst, tick5, tick10, tick20 : std_logic := '0';
begin
  clk <= not clk after 10 ns;
  u5: entity work.timebase generic map(CLK_HZ => 5) port map(clk,rst,tick5);
  u10: entity work.timebase generic map(CLK_HZ => 10) port map(clk,rst,tick10);
  u20: entity work.timebase generic map(CLK_HZ => 20) port map(clk,rst,tick20);
  process
    procedure check_tick(signal t: in std_logic; constant n, k: in positive) is
    begin
      if k mod n = 0 then
        assert t = '1' report "Missing tick at edge " & integer'image(k) severity failure;
      else
        assert t = '0' report "Unexpected tick at edge " & integer'image(k) severity failure;
      end if;
    end procedure;
  begin
    rst <= '1'; wait for 40 ns; rst <= '0';
    for k in 1 to 40 loop
      wait until rising_edge(clk); wait for 1 ns;
      check_tick(tick5,5,k); check_tick(tick10,10,k); check_tick(tick20,20,k);
    end loop;
    report "COMPARE 5/10/20 PASSED" severity note;
    wait;
  end process;
end architecture;

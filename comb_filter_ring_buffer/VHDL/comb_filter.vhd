library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity COMB_FILTER is
    generic (
        SAMPLE_BITS : integer;
        GAIN_SHIFT  : integer
    );
    port (
        clk             : in  std_logic;
        current_sample  : in  std_logic_vector(SAMPLE_BITS-1 downto 0);
        delayed_sample  : in  std_logic_vector(SAMPLE_BITS-1 downto 0);
        comb_output     : out std_logic_vector(SAMPLE_BITS downto 0)
    );
end COMB_FILTER;

architecture BEHAV of COMB_FILTER is
begin
    assert GAIN_SHIFT >= 0 report "GAIN_SHIFT must be >= 0" severity failure;

    process(clk)
        variable x_now_s     : signed(SAMPLE_BITS downto 0);
        variable x_delayed_s : signed(SAMPLE_BITS downto 0);
        variable x_delayed_g : signed(SAMPLE_BITS downto 0);
        variable y_s         : signed(SAMPLE_BITS downto 0);
    begin
        if rising_edge(clk) then
            x_now_s     := resize(signed(current_sample), SAMPLE_BITS+1);
            x_delayed_s := resize(signed(delayed_sample), SAMPLE_BITS+1);
            x_delayed_g := shift_right(x_delayed_s, GAIN_SHIFT);
            y_s         := x_now_s - x_delayed_g;
            comb_output <= std_logic_vector(y_s);
        end if;
    end process;
end BEHAV;

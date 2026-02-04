library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;

entity tb_comb_filter is
end entity;

architecture TB of tb_comb_filter is

    constant CLK_PERIOD  : time := 10 ns;

    constant SAMPLE_BITS : integer := 16;
    constant RAM_DEPTH   : integer := 256;
    constant DELAY       : integer := 200;
    constant GAIN_SHIFT  : integer := 0;

    signal clk : std_logic := '0';
    signal rst : std_logic := '1';

    signal in_sample      : std_logic_vector(SAMPLE_BITS-1 downto 0);
    signal current_sample : std_logic_vector(SAMPLE_BITS-1 downto 0);
    signal delayed_sample : std_logic_vector(SAMPLE_BITS-1 downto 0);
    signal comb_output    : std_logic_vector(SAMPLE_BITS downto 0);

    file fin  : text open read_mode  is "../MATLAB/input_signal.txt";
    file fout : text open write_mode is "../MATLAB/output_vhdl.txt";

begin

    -- clock
    clk <= not clk after CLK_PERIOD/2;

    -- DUTs
    uut_buffer : entity work.RING_BUFFER
        generic map (
            RAM_WIDTH => SAMPLE_BITS,
            RAM_DEPTH => RAM_DEPTH,
            DELAY     => DELAY
        )
        port map (
            clk            => clk,
            rst            => rst,
            in_sample      => in_sample,
            current_sample => current_sample,
            delayed_sample => delayed_sample
        );

    uut_comb : entity work.COMB_FILTER
        generic map (
            SAMPLE_BITS => SAMPLE_BITS,
            GAIN_SHIFT  => GAIN_SHIFT
        )
        port map (
            clk            => clk,
            current_sample => current_sample,
            delayed_sample => delayed_sample,
            comb_output    => comb_output
        );

    -- stimulus + capture
    stim : process
        variable L    : line;
        variable vin  : integer;
        variable Lout : line;
    begin
        -- reset
        in_sample <= (others => '0');
        wait for 3*CLK_PERIOD;
        rst <= '0';
        wait for CLK_PERIOD;

        -- read input samples
        while not endfile(fin) loop
            readline(fin, L);
            read(L, vin);

            in_sample <= std_logic_vector(to_signed(vin, SAMPLE_BITS));

            wait until rising_edge(clk);
            wait for 0 ns;  -- delta-cycle

            write(Lout, to_integer(signed(comb_output)));
            writeline(fout, Lout);
        end loop;


        wait;
    end process;

end architecture;

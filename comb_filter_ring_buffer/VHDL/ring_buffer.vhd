library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RING_BUFFER is
    generic (
        RAM_WIDTH   : integer;
        RAM_DEPTH   : integer;
        DELAY       : integer
    );
    port (
        clk                : in  std_logic;
        rst                : in  std_logic;
        in_sample          : in  std_logic_vector(RAM_WIDTH-1 downto 0);
        current_sample     : out std_logic_vector(RAM_WIDTH-1 downto 0);
        delayed_sample     : out std_logic_vector(RAM_WIDTH-1 downto 0)
    );
end RING_BUFFER;

architecture RTL of RING_BUFFER is
    type ram_t is array (0 to RAM_DEPTH-1) of
        std_logic_vector(RAM_WIDTH-1 downto 0);
    signal ram : ram_t := (others => (others => '0'));

    signal wr_ptr : integer range 0 to RAM_DEPTH-1;

begin
    assert DELAY < RAM_DEPTH report "DELAY must be smaller than RAM_DEPTH" severity failure;

    process(clk)
        variable rd_ptr : integer range 0 to RAM_DEPTH-1;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                wr_ptr         <= 0;
                current_sample <= (others => '0');
                delayed_sample <= (others => '0');
            else
                rd_ptr := (wr_ptr - DELAY + RAM_DEPTH) mod RAM_DEPTH;
                delayed_sample <= ram(rd_ptr);
                current_sample <= in_sample;
                ram(wr_ptr) <= in_sample;
                
                if wr_ptr = RAM_DEPTH-1 then
                    wr_ptr <= 0;
                else
                    wr_ptr <= wr_ptr + 1;
                end if;
            end if;
        end if;
    end process;
end RTL;

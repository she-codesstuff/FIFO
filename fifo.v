// Synchronous FIFO: first in, first out. 8 bits wide, 16 deep.
`timescale 1ns/1ps
module fifo (
    input            clk,
    input            rst,      // reset, active high
    input            wr_en,    // request to write din
    input            rd_en,    // request to read into dout
    input      [7:0] din,
    output reg [7:0] dout,
    output           full,
    output           empty
);
    reg [7:0] mem [0:15];      // storage
    reg [3:0] wr_ptr;          // where the next write goes
    reg [3:0] rd_ptr;          // where the next read comes from
    reg [4:0] count;           // items stored: 0 to 16

`ifdef BUG
    assign full = (count == 15);   // planted bug for the demo
`else
    assign full = (count == 16);
`endif
    assign empty = (count == 0);

    // A request is accepted only if it is safe
    wire do_write = wr_en && !full;
    wire do_read  = rd_en && !empty;

    // Write logic
    always @(posedge clk) begin
        if (rst)
            wr_ptr <= 0;
        else if (do_write) begin
            mem[wr_ptr] <= din;
            wr_ptr      <= wr_ptr + 1;   // 15 wraps to 0
        end
    end

    // Read logic
    always @(posedge clk) begin
        if (rst) begin
            rd_ptr <= 0;
            dout   <= 0;
        end else if (do_read) begin
            dout   <= mem[rd_ptr];
            rd_ptr <= rd_ptr + 1;
        end
    end

    // Item counter
    always @(posedge clk) begin
        if (rst)
            count <= 0;
        else if (do_write && !do_read)
            count <= count + 1;
        else if (do_read && !do_write)
            count <= count - 1;
        // both or neither: no change
    end
endmodule

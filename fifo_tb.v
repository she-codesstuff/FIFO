`timescale 1ns/1ns

module fifo_tb;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, fifo_tb);
    end

    reg        clk = 0, rst = 1, wr_en = 0, rd_en = 0;
    reg  [7:0] din = 0;
    wire [7:0] dout;
    wire       full, empty;

    fifo dut (.clk(clk), .rst(rst), .wr_en(wr_en), .rd_en(rd_en),
              .din(din), .dout(dout), .full(full), .empty(empty));

    always #5 clk = ~clk;              // 10 ns clock

    // Our own copy of what the FIFO should hold
    reg [7:0] model [0:15];
    reg [7:0] expected = 0;            // what dout should be
    integer   head = 0, tail = 0;      // oldest item, next free slot
    integer   size = 0, errors = 0, i;

    // Run one clock cycle and check the result
    task step(input write, input read, input [7:0] data);
        reg write_ok, read_ok;
        begin
            @(negedge clk);            // change inputs away from the active edge
            wr_en = write;  rd_en = read;  din = data;
            write_ok = write && (size < 16);
            read_ok  = read  && (size > 0);

            @(posedge clk); #1;        // wait for the FIFO to update
            if (read_ok) begin
                expected = model[head];
                head = (head + 1) % 16;
                size = size - 1;
            end
            if (write_ok) begin
                model[tail] = data;
                tail = (tail + 1) % 16;
                size = size + 1;
            end
            check;
        end
    endtask

    task check;
        begin
            if (dout !== expected || full !== (size == 16) || empty !== (size == 0)) begin
                errors = errors + 1;
                if (errors <= 5)       // print only the first few
                    $display("FAIL at %0t ns: size=%0d dout=%h expected=%h full=%b empty=%b",
                             $time, size, dout, expected, full, empty);
            end
        end
    endtask
 initial begin 
        repeat (2) @(negedge clk);
        rst = 0;

        $display("Test 1: fill and overflow");
        for (i = 0; i < 18; i = i + 1) step(1, 0, i);

        $display("Test 2: drain and underflow");
        for (i = 0; i < 18; i = i + 1) step(0, 1, 0);

        $display("Test 3: read and write together");
        for (i = 0; i < 5;  i = i + 1) step(1, 0, i);
        for (i = 0; i < 20; i = i + 1) step(1, 1, i + 100);

        $display("Test 4: random traffic");
        for (i = 0; i < 1000; i = i + 1) step($random, $random, $random);

        if (errors == 0) $display("PASS: all checks passed");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule

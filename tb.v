`timescale 1ns/1ps

module tb_apb_master;
    reg         clock;
    reg         reset_n;
    reg         transfer;
    reg  [31:0] address;
    reg  [31:0] wdata;
    reg         write;
    reg         PREADY;

    wire        PSELx;
    wire        PENABLE;
    wire [31:0] PADDR;
    wire [31:0] PWDATA;
    wire        PWRITE;

    apb_master dut (
        .clock(clock),
        .reset_n(reset_n),
        .transfer(transfer),
        .address(address),
        .wdata(wdata),
        .write(write),
        .PREADY(PREADY),
        .PSELx(PSELx),
        .PENABLE(PENABLE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PWRITE(PWRITE)
    );

    initial begin
        clock    = 1'b0;
        reset_n  = 1'b0;
        transfer = 1'b0;
        address  = 32'd0;
        wdata    = 32'd0;
        write    = 1'b0;
        PREADY   = 1'b0;
    end

    always #5 clock = ~clock;

    initial begin
        reset_n  = 1'b0;
        transfer = 1'b0;
        address  = 32'd0;
        wdata    = 32'd0;
        write    = 1'b1;
        PREADY   = 1'b0;

        #20;
        reset_n = 1'b1;

        @(posedge clock);
        transfer = 1'b1;
        address  = 32'hABCD_1234;
        wdata    = 32'h1122_3344;
        write    = 1'b1;

        @(posedge clock);
        transfer = 1'b0;

        repeat (3) @(posedge clock);
        PREADY = 1'b1;

        @(negedge clock);
        PREADY = 1'b0;

        #50;
        $finish;
    end
endmodule

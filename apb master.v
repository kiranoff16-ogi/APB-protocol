module apb_master (
    input  wire        clock,
    input  wire        reset_n,
    input  wire        transfer,
    input  wire [31:0] address,
    input  wire [31:0] wdata,
    input  wire        write,
    input  wire        PREADY,

    output reg         PSELx,
    output reg         PENABLE,
    output reg  [31:0] PADDR,
    output reg  [31:0] PWDATA,
    output reg         PWRITE
);
    parameter IDLE   = 2'b00;
    parameter SETUP  = 2'b01;
    parameter ACCESS = 2'b10;

    reg [1:0] current_state, next_state;

    // Present state logic
    always @(posedge clock or negedge reset_n) begin
        if (!reset_n)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end

    // Next state logic
    always @(*) begin
        next_state = IDLE;
        case (current_state)
            IDLE: begin
                if (transfer)
                    next_state = SETUP;
                else
                    next_state = IDLE;
            end

            SETUP: begin
                next_state = ACCESS;
            end

            ACCESS: begin
                if (PREADY) begin
                    if (transfer)
                        next_state = SETUP;
                    else
                        next_state = IDLE;
                end else begin
                    next_state = ACCESS;
                end
            end

            default: next_state = IDLE;
        endcase
    end

    // Output logic
    always @(posedge clock or negedge reset_n) begin
        if (!reset_n) begin
            PSELx   <= 1'b0;
            PENABLE <= 1'b0;
            PADDR   <= 32'd0;
            PWDATA  <= 32'd0;
            PWRITE  <= 1'b0;
        end else begin
            case (next_state)
                IDLE: begin
                    PSELx   <= 1'b0;
                    PENABLE <= 1'b0;
                end

                SETUP: begin
                    PSELx   <= 1'b1;
                    PENABLE <= 1'b0;
                    PADDR   <= address;
                    PWDATA  <= wdata;
                    PWRITE  <= write;
                end

                ACCESS: begin
                    PSELx   <= 1'b1;
                    PENABLE <= 1'b1;
                end

                default: begin
                    PSELx   <= 1'b0;
                    PENABLE <= 1'b0;
                end
            endcase
        end
    end
endmodule

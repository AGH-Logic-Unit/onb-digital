`timescale 1ns / 1ps

module sync_fifo #(
    parameter int unsigned DATA_WIDTH          = 8,
    parameter int unsigned DEPTH               = 16,
    parameter int unsigned ALMOST_FULL_THRESH  = 14,
    parameter int unsigned ALMOST_EMPTY_THRESH = 2
) (
    input  logic                    clk,
    input  logic                    rst_n,

    // Write interface
    input  logic                    wr_en,
    input  logic [DATA_WIDTH-1:0]   wr_data,
    output logic                    full,
    output logic                    almost_full,

    // Read interface
    input  logic                    rd_en,
    output logic [DATA_WIDTH-1:0]   rd_data,
    output logic                    empty,
    output logic                    almost_empty,

    // Diagnostics / occupancy
    output logic [$clog2(DEPTH):0]  occupancy
);

    // TODO:
    // 1. Declare the RAM memory array: logic [DATA_WIDTH-1:0] mem [0:DEPTH-1]; DONE
    // 2. Implement write (wr_ptr) and read (rd_ptr) pointers. DONE
    // 3. Implement an occupancy counter. DONE
    // 4. Calculate flags: empty, full, almost_empty, almost_full. DONE
    // 5. Handle simultaneous read and write. DONE

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    logic [$clog2(DEPTH)-1:0] wr_ptr, rd_ptr;

    logic do_write, do_read;


    always_ff@(posedge clk, negedge rst_n) begin
        if(!rst_n) begin
            wr_ptr <= '0;
            rd_ptr <= '0;
            occupancy <= '0;
        end
        else begin
            if(do_write == 1) begin
                if(wr_ptr<DEPTH-1) begin
                    wr_ptr <= wr_ptr+1;
                    mem[wr_ptr] <= wr_data;
                end
                else begin
                    wr_ptr <= 0;
                    mem[wr_ptr] <= wr_data;
                end
            end

            if(do_read == 1) begin
                if(rd_ptr<DEPTH-1) begin
                    rd_ptr <= rd_ptr+1;
                    // rd_data <= mem[rd_ptr];
                end
                else begin
                    rd_ptr <= 0;
                    // rd_data <= mem[rd_ptr];
                end
            end     
           
           if(!do_write && do_read) begin
                occupancy <= occupancy-1;
           end
           else if(do_write && !do_read) begin
                occupancy <= occupancy+1;
           end
        
        end
    end

    assign do_write = (wr_en == 1 && (!full || do_read));
    assign do_read = (rd_en == 1 && !empty);

    assign full = (occupancy==DEPTH) ? 1'b1 : 1'b0;
    assign almost_full = (occupancy>=ALMOST_FULL_THRESH && occupancy!=DEPTH) ? 1'b1 : 1'b0;

    assign empty = (occupancy==0) ? 1'b1 : 1'b0;
    assign almost_empty = (occupancy<=ALMOST_EMPTY_THRESH) ? 1'b1 : 1'b0;


    //show-ahead read output, continuously shows data at rd_ptr without extra clock latency
    assign rd_data = mem[rd_ptr];


endmodule

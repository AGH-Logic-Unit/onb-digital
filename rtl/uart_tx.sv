`timescale 1ns / 1ps

module uart_tx #(
    parameter int unsigned CLK_FREQ_HZ = 50_000_000,
    parameter int unsigned BAUD_RATE   = 115_200,
    parameter int unsigned CLKS_PER_BIT = (CLK_FREQ_HZ + BAUD_RATE/2) / BAUD_RATE
) (
    input  logic       clk,
    input  logic       rst_n,

    // Data handshake
    input  logic [7:0] tx_data,
    input  logic       tx_valid, //enables the start
    output logic       tx_ready, //1 when idle 

    // Physical line
    output logic       txd  //this stores the idle (1), then start(0), then data (tx_data[0] -tx_data[7]), then stop (1), over and over 
);

    // TODO:
    // 1. Implement a clock prescaler generating bit clock ticks:
    //    CLKS_PER_BIT = (CLK_FREQ_HZ + BAUD_RATE/2) / BAUD_RATE.
    // 2. Build the state machine (FSM): IDLE, START, DATA, STOP.
    // 3. Transmit data bits in 8N1 format (LSB first).
    // 4. Manage the tx_ready flag to support back-to-back continuous transmission.
    
    
    logic [7:0] data_reg; //internal register to store the data
    logic [2:0] bit_idx; //bit index counter     
    //enumerate the states
    enum {IDLE, START, DATA, STOP} state;

    assign tx_ready = (state == IDLE);
    localparam int CNT_MAX = $clog2(CLKS_PER_BIT);                                                                          localparam logic [CNT_MAX-1:0] CLKS_MAX = CNT_MAX'(CLKS_PER_BIT - 1); //properly sized CLKS_PER_BIT (to be able to compare)
    logic [CNT_MAX-1:0] cnt; //bit period counter
    logic counting;
    assign counting = (cnt < CLKS_MAX);

 
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin  //reset
            state <= IDLE;
            txd <= 1'b1;
            cnt <= '0;
        end
        else begin
            case(state) 
                IDLE: begin
                    txd <= 1'b1;
                    if (tx_ready && tx_valid) begin
                        data_reg <= tx_data;                    
                        state <= START;
                        cnt <= '0;
                    end    
                end
                START: begin
                    txd <= 1'b0;
                    if (counting) begin
                        cnt <= cnt + 1'b1;
                    end
                    else begin
                        cnt <= '0;
                        bit_idx <= '0;
                        state <= DATA;
                    end

                end
                DATA: begin
                    txd <= data_reg[0];
                    if (counting) begin
                        cnt <= cnt + 1'b1;
                    end
                    else begin
                        cnt <= '0;
                        data_reg <= data_reg >> 1;
                        bit_idx <= bit_idx + 1'b1;
                        if (bit_idx == 3'd7) begin
                            state <= STOP;
                        end
                    end
                end
                STOP: begin
                    txd <= 1'b1;
                    if (counting) begin
                        cnt <= cnt + 1'b1;
                    end
                    else begin
                        cnt <= '0;
                        state <= IDLE;
                    end
                end
            endcase
                  
        end        
    end
    


endmodule

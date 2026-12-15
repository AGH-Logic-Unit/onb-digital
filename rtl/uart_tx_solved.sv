`timescale 1ns / 1ps

module uart_tx #(
    parameter int unsigned CLK_FREQ_HZ = 50_000_000,
    parameter int unsigned BAUD_RATE   = 115_200
) (
    input  logic       clk,
    input  logic       rst_n,

    // Data handshake
    input  logic [7:0] tx_data,
    input  logic       tx_valid,
    output logic       tx_ready,

    // Physical line
    output logic       txd
);

    // TODO:
    // 1. Implement a clock prescaler generating bit clock ticks:
    //    CLKS_PER_BIT = (CLK_FREQ_HZ + BAUD_RATE/2) / BAUD_RATE.
    // 2. Build the state machine (FSM): IDLE, START, DATA, STOP.
    // 3. Transmit data bits in 8N1 format (LSB first).
    // 4. Manage the tx_ready flag to support back-to-back continuous transmission.

    // Prescaler
    localparam int unsigned CLKS_PER_BIT = (CLK_FREQ_HZ + BAUD_RATE/2) / BAUD_RATE;
    logic [$clog2(CLKS_PER_BIT):0] baud_cnt;

     typedef enum  logic [1:0] { IDLE, START, DATA, STOP } state_t;
    state_t state, next_state;
    logic [2:0] bit_cnt;

    //FSM
    always_comb begin
    next_state = state;
        case (state)
            IDLE: begin
                if (tx_valid && tx_ready)
                    next_state = START;
                else
                    next_state = IDLE;
            end
            START: begin
                if (baud_cnt == CLKS_PER_BIT - 1)
                    next_state = DATA;
                else
                    next_state = START;
            end
            DATA: begin
                if (bit_cnt == 3'd7 && baud_cnt == CLKS_PER_BIT - 1)
                    next_state = STOP;
                else
                    next_state = DATA;
            end
            STOP: begin
                if (baud_cnt == CLKS_PER_BIT - 1) begin
                    if (tx_valid && tx_ready)
                        next_state = START;
                    else
                        next_state = IDLE;
                end
                else begin
                    next_state = STOP;
                end
            end
            default: begin
                next_state = IDLE;
            end
        endcase
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            baud_cnt <= 0;
        end
        else if(state == IDLE) begin
            baud_cnt <= '0;
        end
        else if (baud_cnt == CLKS_PER_BIT - 1) begin
            baud_cnt <= 0;
        end
        else begin
            baud_cnt <= baud_cnt + 1'b1;
        end
        
    end
   

    //Licznik bitów bit_cnt
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state <= IDLE;
            bit_cnt <= 0;
        end
        else begin
            state <= next_state;
            if(state == DATA) begin
                if(baud_cnt == CLKS_PER_BIT - 1) begin
                    bit_cnt <= bit_cnt + 3'd1;
                end
                else begin
                    bit_cnt <= bit_cnt;
                end
            end
            else if(state != DATA) begin
                bit_cnt <= '0;
            end
        
        end
    end

    //Rejestr 
    logic [7:0] data_reg;
    always_ff @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            data_reg <= '0;
        end
        else if((state == IDLE || ((state == STOP) && (baud_cnt == CLKS_PER_BIT-1))) && tx_valid && tx_ready) begin
            data_reg <= tx_data;
        end
    end


    assign tx_ready = (state == IDLE) || ((state== STOP) && (baud_cnt == CLKS_PER_BIT - 1));
    always_comb begin
        case(state) 
            IDLE: txd = 1'b1;
            STOP: txd = 1'b1;
            START: txd = 1'b0;
            DATA: txd = data_reg[bit_cnt];
            default: txd = 1'b1;
        endcase
    end


endmodule

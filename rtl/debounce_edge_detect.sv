`timescale 1ns / 1ps
//BYLEM NA ZAJEIACH WIEC PODOBNO ZALICZONE JEST, NIE KONCZYLEM TEGO TYLKO ROBILEM WTEDY NA TAMTYCH ZAJEIACH ¯\_(ツ)_/¯
module debounce_edge_detect #(
    parameter int unsigned CLK_FREQ_HZ    = 50_000_000,
    parameter int unsigned STABLE_TIME_MS = 10
) (
    input  logic clk,
    input  logic rst_n,
    input  logic sig_in,
    output logic sig_debounced,
    output logic edge_rise,
    output logic edge_fall
);

    localparam int unsigned CYCLES = (CLK_FREQ_HZ * STABLE_TIME_MS) / 1000;
    localparam int unsigned CNT_W  = (CYCLES > 1) ? $clog2(CYCLES + 1) : 1;

    logic s1, s2;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s1 <= 1'b0;
            s2 <= 1'b0;
        end else begin
            s1 <= sig_in;
            s2 <= s1;
        end
    end

    logic [CNT_W-1:0] cnt;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt           <= '0;
            sig_debounced <= 1'b0;
            edge_rise     <= 1'b0;
            edge_fall     <= 1'b0;
        end else begin
            edge_rise <= 1'b0;
            edge_fall <= 1'b0;

            if (s2 == sig_debounced) begin
                
                cnt <= '0;
            end else begin
                if (cnt == CNT_W'(CYCLES - 1)) begin
                    sig_debounced <= s2;
                    cnt           <= '0;
                    if (s2 && !sig_debounced)
                        edge_rise <= 1'b1;
                    else if (!s2 && sig_debounced)
                        edge_fall <= 1'b1;
                end else begin
                    cnt <= cnt + 1'b1;
                end
            end
        end
    end

endmodule

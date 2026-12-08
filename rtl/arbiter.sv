module arbiter (
    input  logic       clk,
    input  logic       rst,
    input  logic [3:0] req,
    input  logic [3:0] enable,
    output logic [3:0] grant
);
endmodule

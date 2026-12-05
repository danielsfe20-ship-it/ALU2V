`default_nettype none

module tt_um_alu_2bit (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    // Entradas
    wire [2:0] a  = ui_in[2:0];
    wire [2:0] b  = ui_in[5:3];
    wire [1:0] op = ui_in[7:6];

    // Señales internas
    reg [3:0] y;
    reg       c;
    reg       z;
    reg       e;

    // Lógica combinacional
    always @(*) begin
        // Valores por defecto
        y = 4'b0000;
        c = 1'b0;
        e = 1'b0;

        case (op)
            2'b00: begin // ADD
                y = a + b;                 // 3+3 bits → máximo 6 (cabe en 4 bits)
                c = 1'b0;
            end

            2'b01: begin // SUB
                y = a - b;
                c = (a < b);               // 1 = préstamo
            end

            2'b10: begin // MUL
                y = a * b;                 // máximo 7*7=49 → solo tomamos los 4 bits bajos
                c = |(a * b >> 4);         // 1 si hay overflow (bits altos)
            end

            2'b11: begin // DIV
                if (b == 3'b000) begin
                    y = 4'b0000;
                    e = 1'b1;              // Error división por cero
                end else begin
                    y = a / b;
                    e = 1'b0;
                end
            end
        endcase

        // Flag Zero
        z = (y == 4'b0000) && !c && !e;
    end

    // Asignación de salidas
    assign uo_out[3:0] = y;
    assign uo_out[4]   = c;
    assign uo_out[5]   = z;
    assign uo_out[6]   = e;
    assign uo_out[7]   = 1'b0;

    // Pines bidireccionales no usados
    assign uio_out = 8'h00;
    assign uio_oe  = 8'h00;

    // Evitar warnings
    wire _unused = &{ena, clk, rst_n, uio_in};

endmodule

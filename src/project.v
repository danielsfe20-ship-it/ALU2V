`default_nettype none

module tt_um_alu_2bit (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

    // ============================================
    // Entradas
    // ============================================
    wire [2:0] a  = ui_in[2:0];     // Operando A
    wire [2:0] b  = ui_in[5:3];     // Operando B
    wire [1:0] op = ui_in[7:6];     // Código de operación

    // ============================================
    // Señales internas
    // ============================================
    reg  [3:0] y;       // Resultado
    reg        c;       // Carry / Borrow / Overflow
    reg        z;       // Zero
    reg        e;       // Error (división por cero)

    // ============================================
    // Lógica de la ALU
    // ============================================
    always @(*) begin
        y = 4'b0000;
        c = 1'b0;
        e = 1'b0;

        case (op)
            2'b00: begin // ADD
                {c, y} = a + b;
            end

            2'b01: begin // SUB
                {c, y} = a - b;   // c = 1 si hay préstamo
            end

            2'b10: begin // MUL
                {c, y} = a * b;   // c = 1 si el producto necesita más de 4 bits
            end

            2'b11: begin // DIV
                if (b == 0) begin
                    y = 4'b0000;
                    e = 1'b1;     // Error: división por cero
                    c = 1'b0;
                end else begin
                    y = a / b;
                    e = 1'b0;
                    c = 1'b0;
                end
            end
        endcase

        // Flag Zero: solo se activa si el resultado es 0 y no hay error ni carry
        z = (y == 4'b0000) && (c == 1'b0) && (e == 1'b0);
    end

    // ============================================
    // Salidas
    // ============================================
    assign uo_out[3:0] = y;     // Resultado
    assign uo_out[4]   = c;     // Carry / Borrow / Overflow
    assign uo_out[5]   = z;     // Zero
    assign uo_out[6]   = e;     // Error
    assign uo_out[7]   = 1'b0;  // No usado

    // No usamos los pines bidireccionales
    assign uio_out = 8'b00000000;
    assign uio_oe  = 8'b00000000;

    // Evitar warnings de señales no usadas
    wire _unused = &{ena, clk, rst_n, uio_in, 1'b0};

endmodule

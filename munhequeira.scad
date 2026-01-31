// munhequeira.scad
// Modelo OpenSCAD paramétrico - base plana para munhequeira (para impressão 3D em PLA)
// Ajuste os parâmetros abaixo conforme necessário e depois Render (F6) -> Exportar STL.

/////////////////////
// PARÂMETROS (mude aqui)
wrap_length = 180;     // comprimento plano ao redor do pulso (mm) — corresponde à "circunferência"
axial_length = 120;    // comprimento ao longo do antebraço (mm)
thickness = 2;         // espessura a extrudar (mm) — usar 2..4 para PLA rígido
corner_radius = 10;    // raio das extremidades arredondadas (mm)
fillet_steps = 16;     // qualidade do arredondamento

// Fechamento / tira
strap_slot_width = 12;   // largura da ranhura para a tira/velcro (mm)
strap_slot_length = 45;  // comprimento da ranhura (mm)
strap_slot_offset = 8;   // distancia da borda para o início da ranhura (mm)

// Ventilação e alívio
hole_dia = 4;          // diâmetro dos furos de ventilação (mm)
hole_spacing_x = 12;   // espaçamento entre furos ao longo da direção wrap
hole_spacing_y = 14;   // espaçamento entre furos ao longo da direção axial
hole_margin = 10;      // margem das bordas onde não se colocam furos (mm)

// Opções
mirror_for_side = false; // se true, espelha a peça (para usar como versão lado oposto)

/////////////////////
// FUNÇÕES AUXILIARES

// Retorna um retângulo com cantos arredondados centrado na origem
module rounded_rect(w, h, r) {
    // método por minkowski (suporta bom controle de raio)
    minkowski() {
        // retângulo interno
        square([w - 2*r, h - 2*r], center=true);
        // círculo para arredondamento
        circle(r=r, $fn=fillet_steps);
    }
}

module strap_slot(xpos, ypos, slot_w, slot_l, slot_r=slot_w/2) {
    // ranhura retangular com cantos arredondados (orientada no eixo X)
    translate([xpos, ypos, 0])
        rotate([0,0,0])
            minkowski() {
                square([slot_l - 2*slot_r, slot_w - 2*slot_r], center=true);
                circle(r=slot_r, $fn=fillet_steps);
            }
}

module hole(x,y,d) {
    translate([x,y,0]) circle(r=d/2, $fn=12);
}

/////////////////////
// MONTAGEM 2D

module base2d() {
    // base principal com cantos arredondados; centra em X/Y
    rounded_rect(wrap_length, axial_length, corner_radius);
}

module holes_pattern() {
    // cria grid de furos evitando margens e ranhuras
    x_start = -wrap_length/2 + hole_margin;
    x_end   =  wrap_length/2 - hole_margin;
    y_start = -axial_length/2 + hole_margin;
    y_end   =  axial_length/2 - hole_margin;

    for (x = [x_start : hole_spacing_x : x_end])
        for (y = [y_start : hole_spacing_y : y_end])
            // evita colocar furos muito próximos das ranhuras de strap: check simples
            if (abs(x - (wrap_length/2 - strap_slot_offset - strap_slot_length/2)) > (strap_slot_length/2 + 6))
                translate([x,y,0]) circle(r=hole_dia/2, $fn=12);
}

module strap_slots() {
    // coloca 2 ranhuras: uma em cada extremidade (uma fixa e outra para passagem do velcro)
    // ranhura direita (próxima à borda positiva X)
    x_pos_r = wrap_length/2 - strap_slot_offset - strap_slot_length/2;
    // ranhura esquerda (próxima à borda negativa X) — pode servir de passagem/oposição
    x_pos_l = -wrap_length/2 + strap_slot_offset + strap_slot_length/2;

    y_pos = 0; // central verticalmente

    // Subtrai uma ranhura longa + ranhuras pequenas para ajuste (opcional)
    translate([0,0,0]) {
        strap_slot(x_pos_r, y_pos, strap_slot_width, strap_slot_length);
        strap_slot(x_pos_l, y_pos, strap_slot_width, strap_slot_length/2);
    }
}

/////////////////////
// COMPOR O 2D E EXTRUDAR

module munhequeira() {
    difference() {
        // base
        base2d();

        // subtrair ranhuras do strap
        strap_slots();

        // subtrair furos de ventilação
        holes_pattern();
    }
}

/////////////////////
// EXPORTAÇÃO 3D
// linear_extrude para obter a espessura
if (!mirror_for_side) {
    linear_extrude(height=thickness, center=false, convexity=10)
        munhequeira();
} else {
    // espelha em X para versão oposta
    mirror([1,0,0])
        linear_extrude(height=thickness, center=false, convexity=10)
            munhequeira();
}

/* 
Instruções:
1) Abra este arquivo em OpenSCAD.
2) Ajuste parâmetros no topo conforme sua necessidade (wrap_length, axial_length, thickness, etc).
3) Pressione F6 (Render) para gerar a geometria 3D final.
4) File -> Export -> Export as STL para gerar o arquivo STL pronto para impressão.

Observações:
- Este modelo é plano (não curvado). Após imprimir, você pode usar tiras/velcro para fechar ao redor do pulso.
- Para PLA fino, usar brim pequeno para evitar warping.
- Se quiser, eu posso gerar STL com os parâmetros padrão e também commitar os arquivos no repositório.
*/

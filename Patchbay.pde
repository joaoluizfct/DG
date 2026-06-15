// O som do patchbay esta em Audio.pde e o desenho dos módulos no VistaRack.pde. Aqui é só a planta do painel

final int INICIO_DO_RACK_X  = 290;
final int NUMERO_DE_MODULOS = 3; // ENERGIA | AFINAÇÃO | VOZES
final int LARGURA_MODULO_PX = 20;

boolean[] entradaDeCimaOcupada;
boolean[] entradaDeBaixoOcupada;

// Corre uma vez no setup. Calcula onde ficam as entradas de cabo de cada módulo e marca-as todas como livres.
void prepararPatchbay() {
  for (int modulo = 0; modulo < NUMERO_DE_MODULOS; modulo++) {
    // x do centro deste módulo
    int centroX = INICIO_DO_RACK_X + modulo * LARGURA_MODULO_PX + LARGURA_MODULO_PX / 2;
    entradasDeCima.add(new PVector(centroX, 3));                  // entrada de cima
    entradasDeBaixo.add(new PVector(centroX, alturaInterna - 4)); // entrada de baixo
  }
  entradaDeCimaOcupada  = new boolean[NUMERO_DE_MODULOS];
  entradaDeBaixoOcupada = new boolean[NUMERO_DE_MODULOS];
}

// IMPORTANTE: este ficheiro NÃO altera os blocos, só os LÊ. Os blocos são a causa, os três valores de som são o efeito.

// BRILHO do timbre - quantos blocos há (cheio = brilhante)
// TRANSPOSIÇÃO - a altura média dos blocos
// EXTINÇÃO das notas - a idade média dos blocos

// É lido pela VistaSequenciador.pde para animar a grelha.
float relogioAnimacaoCelulas = 0;

// Olha para os blocos da grelha e empurra suavemente os três valores do som nessa direção.
void atualizarAutoAfinacao() {
  // Avança o relógio de animação. Acelera quando há mais blocos. 
  // Quando passa de 20000, volta para trás (para o número não crescer para sempre).
  relogioAnimacaoCelulas += 0.09 + listaDeBlocos.size() * 0.003;
  if (relogioAnimacaoCelulas > 20000) relogioAnimacaoCelulas -= 20000;

  // BRILHO: quantos mais blocos vivos, mais brilhante o timbre.
  int   blocosVivos = contarBlocosVivos();
  float brilhoAlvo = map(blocosVivos, 0, 24, 0.06, 0.34);
  brilhoDoTimbre = lerp(brilhoDoTimbre, brilhoAlvo, 0.004);

  // TRANSPOSIÇÃO: segue a altura média dos blocos.
  float linhaMedia = linhaMediaDosBlocos();
  float alvoTom = map(linhaMedia, 0, 7, 3.5, -3.5);
  transposicaoSemitons = lerp(transposicaoSemitons, alvoTom, 0.012);
  transposicaoSemitons = constrain(transposicaoSemitons, -3.5, 3.5);

  // EXTINÇÃO: segue a idade média dos blocos
  float idadeMedia = idadeMediaDosBlocos();
  float alvoExtincao = map(idadeMedia, 0, 1, 0.022, 0.065);
  velocidadeExtincaoNotas = lerp(velocidadeExtincaoNotas, alvoExtincao, 0.015);
}

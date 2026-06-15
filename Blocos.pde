class Bloco {
  int coluna, linha;
  int toquesQueFaltam, toquesIniciais;

  Bloco(int colunaInicial, int linhaInicial, int toques) {
    coluna = colunaInicial; linha = linhaInicial;
    toquesQueFaltam = toques; toquesIniciais = toques;
  }

  boolean jaMorreu() { return toquesQueFaltam <= 0; }
  float idade() { return 1.0 - toquesQueFaltam / (float)toquesIniciais; }
}

ArrayList<Bloco> listaDeBlocos = new ArrayList<Bloco>();

boolean existeBlocoEm(int coluna, int linha) {
  for (Bloco b : listaDeBlocos)
    if (!b.jaMorreu() && b.coluna == coluna && b.linha == linha) return true;
  return false;
}

void colocarBloco(int coluna, int linha) {
  listaDeBlocos.add(new Bloco(coluna, linha, TOQUES_POR_BLOCO));
}


// BALANCEAMENTO / CONTAS "GENERATIVAS"

// Quantos blocos estão vivos agora, controla o BRILHO do timbre
int contarBlocosVivos() {
  int total = 0;
  for (Bloco b : listaDeBlocos) if (!b.jaMorreu()) total++;
  return total;
}

// A linha média dos blocos vivos, controla a TRANSPOSIÇÃO
float linhaMediaDosBlocos() {
  if (listaDeBlocos.size() == 0) return 3.5;
  float soma = 0, quantos = 0;
  for (Bloco b : listaDeBlocos)
    if (!b.jaMorreu()) { soma += b.linha; quantos++; }
  return quantos > 0 ? soma / quantos : 3.5;
}

// Controla a EXTINÇÃO
float idadeMediaDosBlocos() {
  if (listaDeBlocos.size() == 0) return 0.5;
  float soma = 0, quantos = 0;
  for (Bloco b : listaDeBlocos)
    if (!b.jaMorreu()) { soma += b.idade(); quantos++; }
  return quantos > 0 ? soma / quantos : 0.5;
}

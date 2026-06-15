// DE DIA  → gera mais notas, mais vezes, num registo mais agudo, e o patchbay liga e desliga cabos mais depressa

// DE NOITE → gera menos notas, mais espaçadas, num registo mais grave, e o patchbay move-se devagar

float fatorDeDia = 1.0;

// Modos possíveis de decidir o dia/noite.
final int AMBIENTE_AUTOMATICO = 0;
final int AMBIENTE_DIA = 1;
final int AMBIENTE_NOITE = 2;
int modoDeAmbiente = AMBIENTE_AUTOMATICO;

// Horas
final float HORA_AMANHECER = 7.0;
final float HORA_PLENO_DIA = 10.0;
final float HORA_FIM_DE_TARDE = 18.0;
final float HORA_NOITE_CHEIA  = 21.0;

void atualizarAmbiente() {
  float alvo;

  if (modoDeAmbiente == AMBIENTE_DIA) {
    alvo = 1.0;
  } else if (modoDeAmbiente == AMBIENTE_NOITE) {
    alvo = 0.0;
  } else {
    // Modo automático
    float horaAtual = hour() + minute() / 60.0;
    alvo = fatorDeDiaParaHora(horaAtual);
  }

  // Aproxima o fatorDeDia gradualmente
  fatorDeDia = lerp(fatorDeDia, alvo, 0.02);
}

// fatorDeDiaParaHora() dada uma hora (0 a 24), devolve o fator de dia (0 a 1) com amanhecer e anoitecer suaves
float fatorDeDiaParaHora(float hora) {
  if (hora < HORA_AMANHECER || hora >= HORA_NOITE_CHEIA) {
    return 0.0;
  } else if (hora < HORA_PLENO_DIA) {
    // Amanhecer
    return curvaSuave(map(hora, HORA_AMANHECER, HORA_PLENO_DIA, 0, 1));
  } else if (hora < HORA_FIM_DE_TARDE) {
    return 1.0;
  } else {
    // Anoitecer
    return curvaSuave(map(hora, HORA_FIM_DE_TARDE, HORA_NOITE_CHEIA, 1, 0));
  }
}

// suaviza um valor de 0 a 1 para que as transições comecem e acabem devagar
float curvaSuave(float x) {
  x = constrain(x, 0, 1);
  return x * x * (3 - 2 * x);
}

// FUNÇÕES AUXILIARES
// Quantas notas gerar de cada vez na autogeração. Noite: 1 a 2 notas. Dia: 3 a 5 notas.
int notasPorAutogeracao() {
  int minimo = round(lerp(1, 3, fatorDeDia));
  int extra  = round(lerp(1, 2, fatorDeDia));
  return minimo + (int)random(extra + 1);
}

// Quantos ciclos de silêncio esperar antes de autogerar. Noite: espera mais. Dia: dispara mais cedo.
int ciclosSilencioConformeHora() {
  return round(lerp(6, 3, fatorDeDia));
}

// Deslocamento de afinação, em semitons, aplicado ao sequenciador. De noite desce até uma oitava (-12), para um registo grave. De dia sem descida (0)
float descidaDeRegistoNoturna() {
  return lerp(-12.0, 0.0, fatorDeDia);
}

// Multiplicador de tempo para os cabos do patchbay. De noite a esperas maiores
float fatorDeTempoDosCabos() {
  return lerp(1.8, 1.0, fatorDeDia);
}

// Nome do estado atual, só para a analise
String nomeDoAmbiente() {
  if (modoDeAmbiente == AMBIENTE_DIA)   return "DIA (forcado)";
  if (modoDeAmbiente == AMBIENTE_NOITE) return "NOITE (forcado)";
  return fatorDeDia > 0.5 ? "DIA (auto)" : "NOITE (auto)";
}

int passoAtual = 0;
float tempoNoPassoAtual = 0;
int instanteFrameAnterior = 0;

void avancarRelogio() {
  // Quantos segundos passaram desde o frame anterior
  int agora = millis();
  float segundosDesdeUltimoFrame = constrain((agora - instanteFrameAnterior) / 1000.0, 0, 0.1);
  instanteFrameAnterior = agora;

  // Quanto tempo dura cada passo
  float duracaoDoPasso = 60.0 / (BATIDAS_POR_MINUTO * 2.0);

  // Passar o passo
  tempoNoPassoAtual += segundosDesdeUltimoFrame;
  if (tempoNoPassoAtual >= duracaoDoPasso) {
    tempoNoPassoAtual -= duracaoDoPasso;

    int passoAnterior = passoAtual;
    passoAtual = (passoAtual + 1) % NUMERO_DE_PASSOS;

    // Passou o ciclo
    if (passoAtual == 0 && passoAnterior != 0) {
      aoCompletarCiclo();
    }

    // Toca as notas de todos os blocos que estão nesta coluna e desconta-lhes um toque.
    for (Bloco b : listaDeBlocos) {
      if (!b.jaMorreu() && b.coluna == passoAtual) {
        tocarNota(b.linha);
        b.toquesQueFaltam--;
      }
    }

    // Remove os blocos que acabaram de tocar pela última vez
    for (int i = listaDeBlocos.size() - 1; i >= 0; i--) {
      if (listaDeBlocos.get(i).jaMorreu()) listaDeBlocos.remove(i);
    }
  }
}

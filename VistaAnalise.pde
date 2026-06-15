// Este ecrã não faz parte da obra e serve para nós percebermos o que a câmara está a ver e afinarmos a deteção. 

// Liga-se e desliga-se com a tecla D.
// Em baixo há ainda dois indicadores: o progresso da aprendizagem do fundo e a sensibilidade atual (teclas T/Y).

void desenharVistaDeAnalise() {
  noStroke();
  fill(10, 12, 18);
  rect(0, 0, width, height);

  //A imagem da câmara, a ocupar o ecrã todo
  if (temCamara && camera != null) {
    image(camera, 0, 0, width, height);
  } else {
    // Sem câmara
    fill(20, 25, 32);
    rect(0, 0, width, height);
    fill(150, 160, 175);
    textAlign(CENTER, CENTER);
    text("SEM CAMARA — modo de simulacao", width / 2, height / 2);
  }

  //Grelha de deteção desenhada por cima
  float celulaLargura = width  / (float)NUMERO_DE_PASSOS;
  float celulaAltura  = height / (float)NUMERO_DE_LINHAS;
  noFill();
  for (int linha = 0; linha < NUMERO_DE_LINHAS; linha++) {
    for (int passo = 0; passo < NUMERO_DE_PASSOS; passo++) {
      int   indice = linha * NUMERO_DE_PASSOS + passo;
      // X invertido, tal como na deteção
      float x = (NUMERO_DE_PASSOS - passo - 1) * celulaLargura;
      float y = linha * celulaAltura;

      if (existeBlocoEm(passo, linha)) {
        stroke(coresDasLinhas[linha]); strokeWeight(2);
        rect(x + 1, y + 1, celulaLargura - 2, celulaAltura - 2);
      } else if (tempoPresencaCelula[indice] > 0.1) {
        float progresso = tempoPresencaCelula[indice] / SEGUNDOS_PRESENCA_PARA_BLOCO;
        stroke(255, 220, 0, int(55 + progresso * 200)); strokeWeight(1);
        rect(x, y, celulaLargura - 1, celulaAltura - 1);
      } else if (fracaoMovimentoCelula[indice] > limiarDePresenca * 0.5) {
        stroke(255, 70, 20, int(fracaoMovimentoCelula[indice] * 500)); strokeWeight(0.5);
        rect(x, y, celulaLargura - 1, celulaAltura - 1);
      }
    }
  }
  noStroke();
}

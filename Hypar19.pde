// Линейчатые фигуры (прототип векторного редактора гипаров)
// Хованец В. А. (доработка архитектуры и функций: версия 19)
//
// Действия по нажатию клавиш (английская раскладка):
// h - (help) отображать/скрыть страницу помощи (функции клавиш).
//
// Работа с гипарами:
// g - создать новый пустой гипар и переключиться на него.
// 1..9 - выбрать текущий гипар по номеру (0 — 10-й гипар).
// Tab - дублировать текущий гипар (удобно перед зеркальным отражением).
// s - (save) сохранить все гипары в текстовый файл.
// l - (load) загрузить гипары из текстового файла.
//
// Работа с узлами текущего гипара:
// a - (add) добавить точку в конец списка по щелчку ЛКМ.
// d - (delete) удалить выбранную ЛКМ точку.
// e - (edit) изменить положение точки мышью (ЛКМ - перетащить, ПКМ - объединить близкие).
// n - (nodes) отобразить красным узлы текущего гипара.
// m - (numbers) отобразить номера точек.
// f - (free) очистить список узлов текущего гипара.
//
// Отрисовка и цвет:
// p - (paint) нарисовать все гипары однократно.
// c - (continuously) непрерывно перерисовывать гипары при редактировании/трансформации.
// b - (bases) рисовать при редактировании только контур (базовые линии) и узлы.
// o - (color) рисовать текущий гипар в синих оттенках.
// z - (randomize) рисовать текущий гипар случайным цветом.
// k - (black) рисовать текущий гипар черным цветом.
// x - (mixture) каждый вложенный многоугольник рисуется случайным цветом.
//
// Трансформации и физика (для текущего гипара):
// r - (rotate) вращение мышью по вертикали (повторное нажатие отменяет режим).
// v - (moving) перемещение мышью (повторное нажатие отменяет режим).
// t - (tension) масштабирование мышью по горизонтали (повторное нажатие отменяет режим).
// q - зеркальное отражение текущего гипара относительно оси (задается двумя кликами ЛКМ).
// y - (fly) свободный полет гипара (зацепить и бросить мышью).
// u - полет со случайной корректировкой скоростей при отскоке.
// j - полет со связанными узлами и случайным изменением скоростей при отскоке.
//
// Прочее:
// i - (image) сохранить изображение (Pict/HyparPicXXXX.png).

// -----------------------------------------------------------------------------
// Константы режимов взаимодействия
final int MODE_ADD    = 0;
final int MODE_EDIT   = 1;
final int MODE_DELETE = 2;
final int MODE_ROTATE = 3;
final int MODE_MOVE   = 4;
final int MODE_TENSION = 5;
final int MODE_FLY    = 6;
final int MODE_MIRROR = 7;

// Константы цветовых схем гипара
final int COL_BLACK  = 0;
final int COL_BLUE   = 1;
final int COL_RANDOM = 2;

// Индивидуальные режимы полета гипара
final int FLY_NONE    = 0;
final int FLY_FREE    = 1;
final int FLY_RANDOM  = 2;
final int FLY_CONNECT = 3;

// Общие настройки
int nn_max = 100;       // максимальное количество узлов в одном гипаре
int dn = 15;            // диаметр точки узла
int eps = 10;           // радиус захвата узла мышью
int epsUnion = 30;      // радиус объединения узлов по ПКМ
int tLine = 2;          // толщина черных линий
int tLineColor = 4;     // толщина цветных линий
int tMixColor = 25;     // толщина линий в режиме mixture
int numberPng = 0;      // счетчик сохраненных PNG
int rNumb = 22;         // отступ для вывода номеров узлов
float dalf = QUARTER_PI;
float pi90 = HALF_PI / (90.0 * 2);
float scaleFactor = 1.02;
float velos = 2.0;
color hyparColor = 200; // синяя компонента для режима COL_BLUE

// Состояние редактора
int currentMode = MODE_ADD;
boolean bBases = false;
boolean bContinly = true; // по умолчанию перерисовываем гипар при изменениях
boolean bNumbers = false;
boolean bHelp = false;

boolean bFind = false;    // найден ли узел под курсором
boolean bPress = false;   // зажата ли ЛКМ в режиме редактирования
int numFind = -1;
volatile boolean needRedrawAfterLoad = false; // флаг отложенной перерисовки после загрузки из потока диалога

// Флаги режимов полета
boolean bFlyRandom = false;
boolean bFlyRandConnect = false;
int numbFly = 0;

// Переменные для трансформаций и зеркального отражения
float xcentre = 0f;
float ycentre = 0f;
float angleRot = 0f;

boolean mirrorHasFirstPoint = false;
float mirrorX1, mirrorY1;

// Список гипаров и индекс текущего
ArrayList<Hypar> hypars = new ArrayList<Hypar>();
int curHypar = 0;

// Ресурсы
PFont font;
PImage imgHelp;

// -----------------------------------------------------------------------------
// Класс Hypar — инкапсулирует один гипар (узлы, скорости, связность, стиль)
class Hypar {
  float[][] cn = new float[nn_max][2];
  float[][] vn = new float[nn_max][2];
  int[] nodConnect = new int[nn_max];
  int nn = 0;

  int numPol = 40;
  int numDiv = 20;
  int colorMode = COL_BLACK;
  boolean bMixture = false;
  int flyState = FLY_NONE;

  Hypar() {
    for (int i = 0; i < nn_max; i++) {
      nodConnect[i] = -1;
    }
  }

  Hypar copy() {
    Hypar h = new Hypar();
    h.nn = this.nn;
    h.numPol = this.numPol;
    h.numDiv = this.numDiv;
    h.colorMode = this.colorMode;
    h.bMixture = this.bMixture;
    h.flyState = this.flyState;
    for (int i = 0; i < this.nn; i++) {
      h.cn[i][0] = this.cn[i][0];
      h.cn[i][1] = this.cn[i][1];
      h.vn[i][0] = this.vn[i][0];
      h.vn[i][1] = this.vn[i][1];
      h.nodConnect[i] = this.nodConnect[i];
    }
    return h;
  }

  void addNode(float x, float y) {
    if (nn >= nn_max) {
      println("Достигнут лимит узлов: " + nn_max);
      return;
    }
    cn[nn][0] = x;
    cn[nn][1] = y;
    vn[nn][0] = 0;
    vn[nn][1] = 0;
    nodConnect[nn] = -1;
    nn++;
  }

  void deleteNode(int numDel) {
    if (numDel < 0 || numDel >= nn) return;
    for (int i = numDel; i < nn - 1; i++) {
      cn[i][0] = cn[i + 1][0];
      cn[i][1] = cn[i + 1][1];
      vn[i][0] = vn[i + 1][0];
      vn[i][1] = vn[i + 1][1];
      nodConnect[i] = nodConnect[i + 1];
    }
    nn--;
  }

  void clearNodes() {
    nn = 0;
  }

  int findNode(float x, float y) {
    for (int i = 0; i < nn; i++) {
      if (dist(x, y, cn[i][0], cn[i][1]) < eps) {
        return i;
      }
    }
    return -1;
  }

  void computeCenter() {
    if (nn < 1) return;
    xcentre = 0f;
    ycentre = 0f;
    for (int i = 0; i < nn; i++) {
      xcentre += cn[i][0];
      ycentre += cn[i][1];
    }
    xcentre /= float(nn);
    ycentre /= float(nn);
  }

  void rotateBy(float angle) {
    if (nn < 1) return;
    float c = cos(angle);
    float s = sin(angle);
    for (int i = 0; i < nn; i++) {
      float dx = cn[i][0] - xcentre;
      float dy = cn[i][1] - ycentre;
      cn[i][0] = dx * c - dy * s + xcentre;
      cn[i][1] = dx * s + dy * c + ycentre;
    }
  }

  void moveBy(float dx, float dy) {
    for (int i = 0; i < nn; i++) {
      cn[i][0] += dx;
      cn[i][1] += dy;
    }
  }

  void scaleBy(float factor) {
    if (nn < 1) return;
    for (int i = 0; i < nn; i++) {
      cn[i][0] = (cn[i][0] - xcentre) * factor + xcentre;
      cn[i][1] = (cn[i][1] - ycentre) * factor + ycentre;
    }
  }

  void mirrorOverLine(float x1, float y1, float x2, float y2) {
    if (nn < 1) return;
    float dx = x2 - x1;
    float dy = y2 - y1;
    float lenSq = dx * dx + dy * dy;
    if (lenSq < 1e-6) return; // точки оси совпадают
    for (int i = 0; i < nn; i++) {
      float vx = cn[i][0] - x1;
      float vy = cn[i][1] - y1;
      float t = (vx * dx + vy * dy) / lenSq;
      float projX = x1 + t * dx;
      float projY = y1 + t * dy;
      cn[i][0] = 2.0 * projX - cn[i][0];
      cn[i][1] = 2.0 * projY - cn[i][1];
    }
  }
}

// -----------------------------------------------------------------------------
Hypar activeHypar() {
  if (hypars.size() == 0) {
    hypars.add(new Hypar());
    curHypar = 0;
  }
  return hypars.get(curHypar);
}

String getModeName() {
  switch (currentMode) {
    case MODE_ADD:     return "ADD (a)";
    case MODE_EDIT:    return "EDIT (e)";
    case MODE_DELETE:  return "DELETE (d)";
    case MODE_ROTATE:  return "ROTATE (r)";
    case MODE_MOVE:    return "MOVE (v)";
    case MODE_TENSION: return "TENSION (t)";
    case MODE_FLY:
      if (bFlyRandConnect) return "FLY CONNECT (j)";
      if (bFlyRandom)      return "FLY RANDOM (u)";
      return "FLY (y)";
    case MODE_MIRROR:  return "MIRROR (q)";
  }
  return "";
}

String getColorName(Hypar h) {
  if (h.bMixture) return "MIXTURE";
  if (h.colorMode == COL_BLUE) return "BLUE";
  if (h.colorMode == COL_RANDOM) return "RANDOM";
  return "BLACK";
}

void drawStatusHUD() {
  Hypar h = activeHypar();
  pushStyle();
  noStroke();
  fill(230, 230, 235, 230);
  rect(0, 0, width, 28);
  fill(30);
  textSize(14);
  textAlign(LEFT, CENTER);
  String info = "Гипар " + (curHypar + 1) + "/" + hypars.size() +
                "  |  Узлов: " + h.nn +
                "  |  Режим: " + getModeName() +
                "  |  Цвет: " + getColorName(h) +
                "  |  h - справка";
  text(info, 12, 14);
  popStyle();
}

void updateWindowTitle() {
  Hypar h = activeHypar();
  if (surface != null) {
    surface.setTitle("Hypar " + (curHypar + 1) + "/" + hypars.size() +
                     " | Узлов: " + h.nn +
                     " | Режим: " + getModeName());
  }
}

void setup() {
  size(1200, 800);
  background(240);
  smooth();
  noStroke();
  frameRate(30);

  // Безопасная загрузка шрифта и справки без ошибок в консоли
  File fontFile = new File(dataPath("ArialMT-20.vlw"));
  if (fontFile.exists()) {
    font = loadFont("ArialMT-20.vlw");
    textFont(font, 24);
  } else {
    font = createFont("Arial", 20);
    textFont(font, 20);
  }

  File helpFile = new File(dataPath("imgHyparHelp.png"));
  if (helpFile.exists()) {
    imgHelp = loadImage("imgHyparHelp.png");
  }

  hypars.add(new Hypar());
  curHypar = 0;
  updateWindowTitle();
  drawStatusHUD();
}

void draw() {
  if (bHelp) {
    drawHelpOverlay();
    return;
  }

  if (needRedrawAfterLoad) {
    needRedrawAfterLoad = false;
    Hypar cur = activeHypar();
    if (!bBases && !bContinly) {
      background(240);
      for (int idx = hypars.size() - 1; idx >= 0; idx--) {
        Hypar item = hypars.get(idx);
        if (item.nn >= 2) drawHypar(item);
      }
      if (cur.nn > 0) drawAllNodes(cur.cn, cur.nn, dn, 255);
      drawStatusHUD();
    } else {
      redrawScene(true);
    }
    updateWindowTitle();
  }

  Hypar h = activeHypar();

  // Совмещение близких узлов правой клавишей мыши в режиме EDIT
  if (mousePressed && mouseButton == RIGHT && currentMode == MODE_EDIT) {
    for (int i = 0; i < h.nn; i++) {
      if (dist(mouseX, mouseY, h.cn[i][0], h.cn[i][1]) < epsUnion) {
        h.cn[i][0] = mouseX;
        h.cn[i][1] = mouseY;
      }
    }
    redrawScene(true);
  }

  // Обработка полета: обновляем координаты всех летающих гипаров
  boolean anyFlying = false;
  for (Hypar item : hypars) {
    if (item.flyState == FLY_FREE) {
      flyFree(item.cn, item.vn, item.nn, dn);
      anyFlying = true;
    } else if (item.flyState == FLY_RANDOM) {
      flyFreeRandom(item.cn, item.vn, item.nn, dn);
      anyFlying = true;
    } else if (item.flyState == FLY_CONNECT) {
      flyConnect(item.cn, item.vn, item.nn, dn, item.nodConnect);
      anyFlying = true;
    }
  }

  if (anyFlying) {
    redrawScene(false);
    if (currentMode == MODE_FLY && h.flyState != FLY_NONE) {
      drawAllNodes(h.cn, h.nn, dn, #5253C6);
    }
  }
}

// Полная перерисовка сцены (всех гипаров) с HUD
void redrawScene(boolean showNodes) {
  redrawScene(showNodes, false);
}

void redrawScene(boolean showNodes, boolean forceDraw) {
  redrawSceneRaw(showNodes, forceDraw);
  drawStatusHUD();
}

void redrawSceneRaw(boolean showNodes) {
  redrawSceneRaw(showNodes, false);
}

void redrawSceneRaw(boolean showNodes, boolean forceDraw) {
  background(240);
  // Отрисовка в порядке списка: первый гипар (индекс 0) отрисовывается последним, поверх всех
  for (int idx = hypars.size() - 1; idx >= 0; idx--) {
    Hypar h = hypars.get(idx);
    if (h.nn < 1) continue;

    if (idx == curHypar) {
      if (forceDraw || (bContinly && !bBases)) {
        drawHypar(h);
        if (showNodes) {
          drawAllNodes(h.cn, h.nn, dn, 255);
        }
      } else {
        drawOutline(h.cn, h.nn, dn, false);
        if (showNodes) {
          drawAllNodes(h.cn, h.nn, dn, 255);
        }
      }
    } else {
      // Другие гипары отображаем
      if (!forceDraw && bBases && !bContinly) {
        drawOutline(h.cn, h.nn, dn, false);
      } else {
        drawHypar(h);
      }
    }
  }
}

void drawHelpOverlay() {
  background(245);
  textAlign(LEFT, BASELINE);

  int x = 35;
  int y = 34;
  int dy = 21;

  fill(15, 60, 140);
  textSize(18);
  text("СПРАВКА ПО КОМАНДАМ (английская раскладка; нажмите h для возврата):", x, y);
  y += 28;

  String[] sections = {
    "Работа с гипарами:",
    "  g - создать новый пустой гипар и переключиться на него.",
    "  1..9 - выбрать текущий гипар по номеру (0 — 10-й гипар).",
    "  Tab - дублировать текущий гипар (удобно перед зеркальным отражением).",
    "  s - (save) сохранить все гипары в текстовый файл.",
    "  l - (load) загрузить гипары из текстового файла.",
    "",
    "Работа с узлами текущего гипара:",
    "  a - (add) добавить точку в конец списка по щелчку ЛКМ.",
    "  d - (delete) удалить выбранную ЛКМ точку.",
    "  e - (edit) изменить положение точки мышью (ЛКМ - перетащить, ПКМ - объединить близкие).",
    "  n - (nodes) отобразить красным узлы текущего гипара.",
    "  m - (numbers) отобразить номера точек.",
    "  f - (free) очистить список узлов текущего гипара.",
    "",
    "Отрисовка и цвет:",
    "  p - (paint) нарисовать все гипары однократно.",
    "  c - (continuously) непрерывно перерисовывать гипары при редактировании/трансформации.",
    "  b - (bases) рисовать при редактировании только контур (базовые линии) и узлы.",
    "  o - (color) рисовать текущий гипар в синих оттенках.",
    "  z - (randomize) рисовать текущий гипар случайным цветом.",
    "  k - (black) рисовать текущий гипар черным цветом.",
    "  x - (mixture) каждый вложенный многоугольник рисуется случайным цветом.",
    "",
    "Трансформации и физика (для текущего гипара):",
    "  r - (rotate) вращение мышью по вертикали (повторное нажатие отменяет режим).",
    "  v - (moving) перемещение мышью (повторное нажатие отменяет режим).",
    "  t - (tension) масштабирование мышью по горизонтали (повторное нажатие отменяет режим).",
    "  q - зеркальное отражение текущего гипара относительно оси (задается двумя кликами ЛКМ).",
    "  y - (fly) свободный полет гипара (зацепить и бросить мышью).",
    "  u - полет со случайной корректировкой скоростей при отскоке.",
    "  j - полет со связанными узлами и случайным изменением скоростей при отскоке.",
    "",
    "Прочее:",
    "  h - (help) отображать/скрыть страницу помощи (функции клавиш).",
    "  i - (image) сохранить изображение (Pict/HyparPicXXXX.png)."
  };

  for (String line : sections) {
    if (line.length() == 0) {
      y += 6;
      continue;
    }
    if (!line.startsWith("  ")) {
      fill(20, 70, 150);
      textSize(16);
    } else {
      fill(25);
      textSize(15);
    }
    text(line, x, y);
    y += dy;
  }

  textSize(24);
}

// -----------------------------------------------------------------------------
// События мыши
void mousePressed() {
  if (bHelp) return;
  Hypar h = activeHypar();

  if (mouseButton == LEFT && currentMode == MODE_ADD) {
    h.addNode(mouseX, mouseY);
    if (bContinly && !bBases && h.nn >= 2) {
      redrawScene(true);
    } else {
      drawNode(h.cn, h.nn - 1, dn, 0);
      if (bNumbers) writeNumbers(h.cn, h.nn);
      drawStatusHUD();
    }
    updateWindowTitle();
    return;
  }

  if (mouseButton == LEFT && currentMode == MODE_EDIT) {
    bPress = true;
    numFind = h.findNode(mouseX, mouseY);
    bFind = (numFind != -1);
    return;
  }

  if (mouseButton == LEFT && currentMode == MODE_DELETE) {
    numFind = h.findNode(mouseX, mouseY);
    if (numFind != -1) {
      h.deleteNode(numFind);
      redrawScene(true);
      updateWindowTitle();
    }
    return;
  }

  if (mouseButton == LEFT && currentMode == MODE_MIRROR) {
    if (!mirrorHasFirstPoint) {
      mirrorX1 = mouseX;
      mirrorY1 = mouseY;
      mirrorHasFirstPoint = true;
      fill(#FF0000);
      noStroke();
      ellipse(mirrorX1, mirrorY1, 10, 10);
    } else {
      float mirrorX2 = mouseX;
      float mirrorY2 = mouseY;
      h.mirrorOverLine(mirrorX1, mirrorY1, mirrorX2, mirrorY2);
      mirrorHasFirstPoint = false;
      redrawScene(false);
      // Показываем проведенную ось симметрии
      stroke(#FF0000);
      strokeWeight(1);
      line(mirrorX1, mirrorY1, mirrorX2, mirrorY2);
      noStroke();
    }
  }
}

void mouseReleased() {
  if (currentMode == MODE_EDIT) {
    if (bPress && !bBases) {
      redrawScene(true, true);
    }
    bPress = false;
  } else if ((currentMode == MODE_ROTATE || currentMode == MODE_MOVE || currentMode == MODE_TENSION) && !bBases) {
    redrawScene(true, true);
  }
}

void mouseMoved() {
  if (bHelp) return;
  Hypar h = activeHypar();

  if (currentMode == MODE_EDIT && !bPress) {
    if (bFind && numFind >= 0 && numFind < h.nn &&
        dist(mouseX, mouseY, h.cn[numFind][0], h.cn[numFind][1]) >= eps) {
      drawNode(h.cn, numFind, dn, 255);
      bFind = false;
    }
    int found = h.findNode(mouseX, mouseY);
    if (found != -1) {
      drawNode(h.cn, found, dn, #FF0000);
      bFind = true;
      numFind = found;
    }
  }
}

void mouseDragged() {
  if (bHelp) return;
  Hypar h = activeHypar();

  if (currentMode == MODE_EDIT && bFind && bPress) {
    h.cn[numFind][0] = float(mouseX);
    h.cn[numFind][1] = float(mouseY);
    redrawScene(true);
    return;
  }

  if (currentMode == MODE_ROTATE) {
    int mouseYstep = pmouseY - mouseY;
    if (mouseYstep > 0) angleRot = -pi90;
    else if (mouseYstep < 0) angleRot = pi90;
    else angleRot = 0;

    h.rotateBy(angleRot);
    redrawScene(true);
    fill(#26FC5A);
    ellipse(xcentre, ycentre, 20, 20);
    return;
  }

  if (currentMode == MODE_MOVE) {
    float dx = float(mouseX - pmouseX);
    float dy = float(mouseY - pmouseY);
    h.moveBy(dx, dy);
    redrawScene(true);
    return;
  }

  if (currentMode == MODE_TENSION) {
    int mouseXstep = mouseX - pmouseX;
    float myscale = 1.0;
    if (mouseXstep > 0) myscale = scaleFactor;
    else if (mouseXstep < 0) myscale = 2.0 - scaleFactor;

    h.scaleBy(myscale);
    redrawScene(true);
    fill(#26FC5A);
    ellipse(xcentre, ycentre, 20, 20);
    return;
  }

  if (currentMode == MODE_FLY) {
    float vx = velos * float(mouseX - pmouseX);
    float vy = velos * float(mouseY - pmouseY);
    for (int i = 0; i < h.nn; i++) {
      h.vn[i][0] = vx;
      h.vn[i][1] = vy;
    }
    if (bFlyRandConnect) {
      for (int i = 0; i < h.nn; i++) h.nodConnect[i] = -1;
      for (int i = 0; i < h.nn - 1; i++) {
        if (h.nodConnect[i] == -1) {
          for (int j = i + 1; j < h.nn; j++) {
            if (h.nodConnect[j] == -1 &&
                dist(h.cn[i][0], h.cn[i][1], h.cn[j][0], h.cn[j][1]) < 3) {
              h.nodConnect[i] = i;
              h.nodConnect[j] = i;
            }
          }
        }
      }
    }
    numbFly++;
    if (numbFly > 1) {
      if (bFlyRandConnect) h.flyState = FLY_CONNECT;
      else if (bFlyRandom) h.flyState = FLY_RANDOM;
      else                 h.flyState = FLY_FREE;
    }
  }
}

// -----------------------------------------------------------------------------
// Обработка клавиатуры
void switchMode(int targetMode) {
  if (currentMode == targetMode && targetMode != MODE_ADD) {
    currentMode = MODE_ADD; // повторное нажатие возвращает в режим добавления
  } else {
    currentMode = targetMode;
  }
  bFind = false;
  bPress = false;
  mirrorHasFirstPoint = false;
  if (currentMode != MODE_FLY) {
    bFlyRandom = false;
    bFlyRandConnect = false;
  }
  updateWindowTitle();
  if (!bHelp) {
    redrawScene(currentMode == MODE_ADD || currentMode == MODE_EDIT || currentMode == MODE_DELETE);
  }
}

char resolveKeyChar() {
  if (keyCode >= 'A' && keyCode <= 'Z') {
    return Character.toLowerCase((char) keyCode);
  }
  if (keyCode >= '0' && keyCode <= '9') {
    return (char) keyCode;
  }
  if (key == '\t' || keyCode == TAB) {
    return '\t';
  }
  char k = Character.toLowerCase(key);
  // Резерв для русской раскладки, если keyCode не латинский
  String ru = "фисвуапршолдьтщзйкыегмцчня";
  String en = "abcdefghijklmnopqrstuvwxyz";
  int idx = ru.indexOf(k);
  if (idx >= 0) return en.charAt(idx);
  return k;
}

void keyPressed() {
  char k = resolveKeyChar();

  // Справка
  if (k == 'h') {
    bHelp = !bHelp;
    if (!bHelp) {
      redrawScene(currentMode == MODE_ADD || currentMode == MODE_EDIT);
    }
    return;
  }
  if (bHelp) return;

  Hypar h = activeHypar();

  // Переключение режимов работы
  if (k == 'a') { switchMode(MODE_ADD); return; }
  if (k == 'e') { switchMode(MODE_EDIT); return; }
  if (k == 'd') { switchMode(MODE_DELETE); return; }
  if (k == 'q') { switchMode(MODE_MIRROR); return; }
  if (k == 'v') { switchMode(MODE_MOVE); return; }

  if (k == 'r') {
    switchMode(MODE_ROTATE);
    if (currentMode == MODE_ROTATE && h.nn > 0) h.computeCenter();
    return;
  }
  if (k == 't') {
    switchMode(MODE_TENSION);
    if (currentMode == MODE_TENSION && h.nn > 0) h.computeCenter();
    return;
  }

  // Режимы полета
  if (k == 'y') {
    switchMode(MODE_FLY);
    bFlyRandom = false;
    bFlyRandConnect = false;
    numbFly = 0;
    if (currentMode != MODE_FLY) {
      h.flyState = FLY_NONE;
    }
    return;
  }
  if (k == 'u') {
    currentMode = MODE_FLY;
    bFlyRandom = !bFlyRandom;
    bFlyRandConnect = false;
    numbFly = 0;
    if (!bFlyRandom && h.flyState == FLY_RANDOM) h.flyState = FLY_NONE;
    updateWindowTitle();
    redrawScene(true);
    return;
  }
  if (k == 'j') {
    currentMode = MODE_FLY;
    bFlyRandConnect = !bFlyRandConnect;
    bFlyRandom = false;
    numbFly = 0;
    if (!bFlyRandConnect && h.flyState == FLY_CONNECT) h.flyState = FLY_NONE;
    updateWindowTitle();
    redrawScene(true);
    return;
  }

  // Управление несколькими гипарами
  if (k == 'g') {
    hypars.add(new Hypar());
    curHypar = hypars.size() - 1;
    currentMode = MODE_ADD;
    redrawScene(true);
    updateWindowTitle();
    return;
  }
  if (key == TAB) {
    hypars.add(h.copy());
    curHypar = hypars.size() - 1;
    redrawScene(true);
    updateWindowTitle();
    return;
  }
  if (k >= '1' && k <= '9') {
    int idx = k - '1';
    if (idx < hypars.size()) {
      curHypar = idx;
      redrawScene(true);
      updateWindowTitle();
    }
    return;
  }
  if (k == '0') {
    if (hypars.size() >= 10) {
      curHypar = 9;
      redrawScene(true);
      updateWindowTitle();
    }
    return;
  }

  // Очистка и отображение
  if (k == 'f') {
    h.clearNodes();
    redrawScene(true);
    updateWindowTitle();
    return;
  }
  if (k == 'n') {
    drawAllNodes(h.cn, h.nn, dn, #FF0000);
    return;
  }
  if (k == 'm') {
    bNumbers = !bNumbers;
    redrawScene(true);
    return;
  }
  if (k == 'b') {
    bBases = !bBases;
    bContinly = !bBases;
    redrawScene(true);
    return;
  }
  if (k == 'c') {
    bContinly = !bContinly;
    if (bContinly) bBases = false;
    redrawScene(true, bContinly);
    return;
  }
  if (k == 'p') {
    redrawScene(false, true);
    return;
  }

  // Цветовые схемы
  if (k == 'o') {
    h.colorMode = COL_BLUE;
    h.bMixture = false;
    redrawScene(false, true);
    return;
  }
  if (k == 'k') {
    h.colorMode = COL_BLACK;
    h.bMixture = false;
    redrawScene(false, true);
    return;
  }
  if (k == 'z') {
    h.colorMode = COL_RANDOM;
    h.bMixture = false;
    redrawScene(false, true);
    return;
  }
  if (k == 'x') {
    h.bMixture = !h.bMixture;
    redrawScene(false, true);
    return;
  }

  // Сохранение / загрузка
  if (k == 'i') {
    numberPng++;
    redrawSceneRaw(false);
    saveFrame("Pict/HyparPic" + nf(numberPng, 4) + ".png");
    drawStatusHUD();
    println("Сохранено: Pict/HyparPic" + nf(numberPng, 4) + ".png");
    return;
  }
  if (k == 's') {
    selectOutput("Сохранить проект гипаров (.txt):", "saveProjectFile", new File(sketchPath("hypar_project.txt")));
    return;
  }
  if (k == 'l') {
    selectInput("Загрузить проект гипаров (.txt):", "loadProjectFile", new File(sketchPath("")));
    return;
  }
}

// -----------------------------------------------------------------------------
// Сохранение и загрузка в текстовый файл
void saveProjectFile(File selection) {
  if (selection == null) return;
  String path = selection.getAbsolutePath();
  if (!path.toLowerCase().endsWith(".txt")) {
    path += ".txt";
  }
  ArrayList<String> lines = new ArrayList<String>();
  lines.add("HYPAR_PROJECT_V2");
  lines.add("FLAGS " + curHypar + " " + (bBases ? 1 : 0) + " " + (bContinly ? 1 : 0) + " " + (bNumbers ? 1 : 0));
  lines.add("COUNT " + hypars.size());
  for (int idx = 0; idx < hypars.size(); idx++) {
    Hypar h = hypars.get(idx);
    lines.add("HYPAR " + idx);
    lines.add("PARAMS " + h.numPol + " " + h.numDiv + " " + h.colorMode + " " + (h.bMixture ? 1 : 0) + " " + h.flyState);
    lines.add("NODES " + h.nn);
    for (int i = 0; i < h.nn; i++) {
      lines.add(h.cn[i][0] + " " + h.cn[i][1] + " " + h.vn[i][0] + " " + h.vn[i][1] + " " + h.nodConnect[i]);
    }
  }
  saveStrings(path, lines.toArray(new String[0]));
  println("Проект сохранен в " + path);
}

void loadProjectFile(File selection) {
  if (selection == null) return;
  String[] lines = loadStrings(selection.getAbsolutePath());
  if (lines == null || lines.length == 0) {
    println("Ошибка чтения файла.");
    return;
  }

  ArrayList<Hypar> loaded = new ArrayList<Hypar>();
  Hypar current = null;
  int expectedNodes = 0;
  int savedCurHypar = 0;

  for (String raw : lines) {
    String line = trim(raw);
    if (line.length() == 0) continue;
    String[] parts = splitTokens(line);

    if (parts[0].equals("FLAGS") && parts.length >= 5) {
      savedCurHypar = int(parts[1]);
      bBases = (int(parts[2]) == 1);
      bContinly = (int(parts[3]) == 1);
      bNumbers = (int(parts[4]) == 1);
    } else if (parts[0].equals("HYPAR")) {
      current = new Hypar();
      loaded.add(current);
    } else if (parts[0].equals("PARAMS") && current != null && parts.length >= 5) {
      current.numPol = int(parts[1]);
      current.numDiv = int(parts[2]);
      current.colorMode = int(parts[3]);
      current.bMixture = (int(parts[4]) == 1);
      if (parts.length >= 6) {
        current.flyState = int(parts[5]);
      }
    } else if (parts[0].equals("NODES") && current != null && parts.length >= 2) {
      expectedNodes = int(parts[1]);
    } else if (current != null && expectedNodes > 0 && parts.length >= 2) {
      int idx = current.nn;
      current.addNode(float(parts[0]), float(parts[1]));
      if (parts.length >= 5 && current.nn > idx) {
        current.vn[idx][0] = float(parts[2]);
        current.vn[idx][1] = float(parts[3]);
        current.nodConnect[idx] = int(parts[4]);
      }
      expectedNodes--;
    }
  }

  if (loaded.size() > 0) {
    hypars = loaded;
    curHypar = constrain(savedCurHypar, 0, hypars.size() - 1);
    currentMode = MODE_EDIT;
    needRedrawAfterLoad = true;
    println("Загружено гипаров: " + hypars.size());
  }
}

// -----------------------------------------------------------------------------
// Процедуры рисования
void drawNode(float[][] c, int numberNote, int d, int mycolor) {
  strokeWeight(1);
  stroke(0);
  fill(mycolor);
  ellipse(int(c[numberNote][0]), int(c[numberNote][1]), d, d);
}

void drawAllNodes(float[][] c, int n, int d, int mycolor) {
  for (int i = 0; i < n; i++) {
    drawNode(c, i, d, mycolor);
  }
  if (bNumbers) writeNumbers(c, n);
}

void drawOutline(float[][] c, int n, int d, boolean clearBg) {
  if (n < 1) return;
  if (clearBg) background(240);
  strokeWeight(tLine);
  stroke(0);
  for (int i = 0; i < n - 1; i++) {
    line(int(c[i][0]), int(c[i][1]), int(c[i + 1][0]), int(c[i + 1][1]));
    drawNode(c, i, d, 255);
  }
  line(int(c[n - 1][0]), int(c[n - 1][1]), int(c[0][0]), int(c[0][1]));
  drawNode(c, n - 1, d, 255);
  if (bNumbers) writeNumbers(c, n);
}

void drawOnlyLine(float[][] c, int n) {
  if (n < 1) return;
  for (int i = 0; i < n - 1; i++) {
    line(int(c[i][0]), int(c[i][1]), int(c[i + 1][0]), int(c[i + 1][1]));
  }
  line(int(c[n - 1][0]), int(c[n - 1][1]), int(c[0][0]), int(c[0][1]));
}

void drawHypar(Hypar h) {
  if (h.nn < 2) return;

  float[][] one = new float[nn_max][2];
  float[][] two = new float[nn_max][2];
  for (int i = 0; i < h.nn; i++) {
    one[i][0] = h.cn[i][0];
    one[i][1] = h.cn[i][1];
  }

  float colR = 0, colG = 0, colB = 0;
  float alfa = 255;

  if (!h.bMixture && h.colorMode == COL_RANDOM) {
    colR = random(255);
    colG = random(255);
    colB = random(255);
  }

  float t = 1.0 / h.numDiv;
  for (int k = 0; k < h.numPol - 1; k++) {
    if (h.bMixture) {
      colR = random(255);
      colG = random(255);
      colB = random(255);
      strokeWeight(tMixColor);
      alfa = map(k, 0, h.numPol - 1, 255, 0);
      stroke(colR, colG, colB, alfa);
    } else if (h.colorMode == COL_RANDOM) {
      strokeWeight(tLineColor);
      alfa = map(k, 0, h.numPol - 1, 255, 0);
      stroke(colR, colG, colB, alfa);
    } else if (h.colorMode == COL_BLUE) {
      strokeWeight(tLineColor);
      alfa = map(k, 0, h.numPol - 1, 130, 0);
      stroke(20, 20, hyparColor, alfa);
    } else {
      strokeWeight(tLine);
      stroke(0, 0, 0, 255);
    }

    drawOnlyLine(one, h.nn);

    for (int i = 0; i < h.nn - 1; i++) {
      two[i][0] = one[i][0] + t * (one[i + 1][0] - one[i][0]);
      two[i][1] = one[i][1] + t * (one[i + 1][1] - one[i][1]);
    }
    two[h.nn - 1][0] = one[h.nn - 1][0] + t * (one[0][0] - one[h.nn - 1][0]);
    two[h.nn - 1][1] = one[h.nn - 1][1] + t * (one[0][1] - one[h.nn - 1][1]);

    for (int i = 0; i < h.nn; i++) {
      one[i][0] = two[i][0];
      one[i][1] = two[i][1];
    }
  }
}

void writeNumbers(float[][] c, int n) {
  fill(#FF0000);
  for (int i = 0; i < n; i++) {
    float a = (i % 8) * dalf;
    text(str(i), int(c[i][0]) + rNumb * cos(a), int(c[i][1]) + rNumb * sin(a));
  }
}

// -----------------------------------------------------------------------------
// Физика полета
void flyFree(float[][] cn, float[][] vn, int nn, int dn) {
  for (int i = 0; i < nn; i++) {
    cn[i][0] += vn[i][0];
    cn[i][1] += vn[i][1];
  }
  for (int i = 0; i < nn; i++) {
    if (cn[i][0] < 0.5 * dn) {
      cn[i][0] = 0.5 * dn;
      vn[i][0] = -vn[i][0];
    }
    if (cn[i][0] > width - 0.5 * dn) {
      cn[i][0] = width - 0.5 * dn;
      vn[i][0] = -vn[i][0];
    }
    if (cn[i][1] < 0.5 * dn) {
      cn[i][1] = 0.5 * dn;
      vn[i][1] = -vn[i][1];
    }
    if (cn[i][1] > height - 0.5 * dn) {
      cn[i][1] = height - 0.5 * dn;
      vn[i][1] = -vn[i][1];
    }
  }
}

void flyFreeRandom(float[][] cn, float[][] vn, int nn, int dn) {
  for (int i = 0; i < nn; i++) {
    cn[i][0] += vn[i][0];
    cn[i][1] += vn[i][1];
  }
  for (int i = 0; i < nn; i++) {
    if (cn[i][0] < 0.5 * dn) {
      cn[i][0] = 0.5 * dn;
      vn[i][0] = -vn[i][0] * random(0.5, 1.01);
    }
    if (cn[i][0] > width - 0.5 * dn) {
      cn[i][0] = width - 0.5 * dn;
      vn[i][0] = -vn[i][0] * random(0.5, 1.01);
    }
    if (cn[i][1] < 0.5 * dn) {
      cn[i][1] = 0.5 * dn;
      vn[i][1] = -vn[i][1] * random(0.5, 1.01);
    }
    if (cn[i][1] > height - 0.5 * dn) {
      cn[i][1] = height - 0.5 * dn;
      vn[i][1] = -vn[i][1] * random(0.5, 1.01);
    }
  }
}

void flyConnect(float[][] cn, float[][] vn, int nn, int dn, int[] nodConnect) {
  for (int i = 0; i < nn; i++) {
    cn[i][0] += vn[i][0];
    cn[i][1] += vn[i][1];
  }
  for (int i = 0; i < nn; i++) {
    if (cn[i][0] < 0.5 * dn) {
      cn[i][0] = 0.5 * dn;
      vn[i][0] = -vn[i][0] * random(0.8, 1.1);
    }
    if (cn[i][0] > width - 0.5 * dn) {
      cn[i][0] = width - 0.5 * dn;
      vn[i][0] = -vn[i][0] * random(0.8, 1.1);
    }
    if (cn[i][1] < 0.5 * dn) {
      cn[i][1] = 0.5 * dn;
      vn[i][1] = -vn[i][1] * random(0.8, 1.1);
    }
    if (cn[i][1] > height - 0.5 * dn) {
      cn[i][1] = height - 0.5 * dn;
      vn[i][1] = -vn[i][1] * random(0.8, 1.1);
    }
  }

  for (int i = 0; i < nn; i++) {
    if (nodConnect[i] >= 0) {
      for (int j = i + 1; j < nn; j++) {
        if (nodConnect[j] == i) {
          cn[j][0] = cn[i][0];
          cn[j][1] = cn[i][1];
          vn[j][0] = vn[i][0];
          vn[j][1] = vn[i][1];
        }
      }
    }
  }
}

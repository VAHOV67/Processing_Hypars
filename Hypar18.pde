
// Линейчатые фигуры
// Хованец В. А.

// Действия по нажатию клавиш.
// h - (help) отображать страницу помощи (функции клавиш).
// Повторное нажатие h убирает help и переисовывает фигуру.

// a - (add) - добавить точку в конец списка по щелчку мыши.
// d - (delete)  - удалить выбранную мышью точку.
// e - (edit) - изменить положение точки мышью. Захваченная точка выделяется красным.
// p - (paint) - нарисовать фигуру однократно (только линии).
// c - (continuously) - перерисовывать фигуру при редактировании положения точки.
// n - (nodes) - отобразить красным узлы (точки) рисунка.
// b - (bases) - рисовать при редактировании только линии и узлы.
// f - (free) - очистить (освободить) список узлов.
// m - (numbers) - отобразить номера точек.
// o - (color) - рисуем одноцветный гипар
// z - (randomize) рисуем  гипар случайным цветом
// k - (black) - рисуем гипар черным.
// x - (mixture) - каждый вложенный многоугольник рисуется случайным цветом.
// r - (rotate) - вращаем изображение мышью (двигаем мышь по вертикали),
// повторное нажатие отменяет режим.
// v - (moving) - перемещаем  изображение мышью, повторное нажатие отменяет режим.
// t - (tension) - растягиваем/сжимаем  изображение мышью горизонтали, 
// повторное нажатие клавиши отменяет режим.
// y - (fly) - полет гипара.
// u - случайная корректировка скоростей всех узлов в полёте.
// j - полет со случайным изменением скоростей узлов вне области близости.

// i - (image) - сохраняем изображение(img) однократно.

// s - (save) - сохранить данные и массив cn в текстовый файл.
// l - (load) - загрузить данные из текстового файла.

// Построить на экране еще один гипар.
// Текущий гипар выбирается по его номеру (нажать цифру).
// Зеркально отобразить гипар около выбранной (нарисованной)
// оси симметрии.
// Масштабировать или  переместить выбранный гипар.

// Шаг 1. Создадим двумерный массив узлов.
// Заполним его координатами точек по щелчкам левой кл. мыши.
// Надо отметить особенности обработки событий мыши.
// Построим на массиве полигон.
// Здесь написаны процедуры mousePressed, mouseReleased, addNode,
// drawNode, drawAllNodes, drawOutline.

// Шаг 2. При редактировании будем перемещать мышь и менять цвет точек при попадании на узел.
// Код корректно работает только в событии mouseMoved.

// Шаг 3. Добавим массив координат узлов в параметры процедур рисования узлов.

// Шаг 4. По нажатию мыши перетаскиваем выбранный узел и перерисовываем линии.
// А изменение положения узла корректно работает тольк в событии MouseDragged.

// Шаг 5. Строим гипары. С двумя рабочими массивами перерисовывает медленно.

// Шаг 6. Надо в процедуре Hypar сделать один рабочий массив. Не получается.
// Перерисывывать через 5-10 событий MouseDragge (используем frameRate).

// Шаг 7. Наведем порядок с логическими переменными и соответствующими действиями.

// Шаг 8. Будем рисовать цветные линии. Используем режим HSB, выбрав один цвет
// и меняя остальные параметры. Для линий режим HSB не работает. Все только
// через stroke. Поэтому, вначале выбираем рандомный цвет, затем меняем его яркость
// Например, так: stroke (random(255), random(255), random(255), i/5);

// Шаг 9. Режим разноцветных вложенных многоугольников.
// Сохраним изображения в формате png с последовательной нумерацией файлов.
// Реализуем удаление узлов. Удаление работает в режиме Edit.

// Шаг 10. Вывод номеров узлов. Систематизировал наборы формальных параметров.

// Шаг 11. Пора сделать help. Самый простой способ - загружать с помощью
// loadImage (https://processing.org/reference/loadImage_.html) и переисовывать
// при сбросе help.

// Шаг 12. Поворот всего изображения мышью. Фигура плывет.

// Шаг 13. Надо бы держать кординаты узлов в вещественном массиве.
// Теперь вращение идет правильно.

// Реализуем перемещение и масштабирование.

// Шаг 14. В режиме редактирования по правой клавише мыши узлы, попавшие
// в область близости перемещаются в местоположение мыши.
// Исправлено удаление. Введены режимы одноцветного и сучайного выбора цвета.

// Шаг 15. Полёт гипара с отскоком от краев.

// Шаг 16. Случайная корректировка скоростей узлов в полёте (команда u). 
// Узлы в области близости имеют одинаковую  исходную скорость (команда j).

// Шаг 17. Узлы в области близости получают одинаковую  случайную скорость (команда j).

// Шаг 18. Стартуем с любимого гипара в режиме команды j.

//-----------------------------------------------------------------------------
// Улучшения.
//
// Удаление случайного узла или добавление в конец с интервалом 10 сек. в режиме j.
//
//
//-----------------------------------------------------------------------------

boolean bAdd = true; // по умолчанию начинаем с добавления точек
boolean bBases = false;
boolean bNodes = false;
boolean bEdit = false;
boolean bFind = false; // истина при попадании мыши на узел
boolean bPress = false; // нажата клавиша мыши в режиме edit
boolean bPaint = false; // рисуем гипар
boolean bFree = false; // очищаем список и экран
boolean bContinly = false; // перерисовываем гипар при редактировании
boolean bColorHyp = false; // рисуем и перерисовываем гипар в цвете
boolean bColorHyparRand = false; // рисуем и перерисовываем гипар в случайном цвете
boolean bBlack = false; // рисуем и перерисовываем черный гипар
boolean bImageSave = false;
boolean bMixture = false;
boolean bDelete = false;
boolean bNumbers = false;
boolean bHelp = false;
//boolean bAnyKeyPress = false;
boolean bRotate = false;
boolean bMoving = false;
boolean bTension = false;
boolean bFly = false;
boolean bFlyRandom = false;
boolean bFlayRandConnect = false;

int nn_max = 100; // number nodes - максимальное количество узлов
int nn = 0; // number nodes - текущее количество узлов
int dn = 15; // diameter node - диаметр точки на месте узла
int eps = 10; // близость к узлу
int numFind; // номер узла в близости eps
int tLine = 2; // толщина линий черного цвета
int numPol = 40; // количество вложенных многоугольников
int numDiv = 20; // количество делений строны многоугольника
int tLineColor = 4; // толщина цветных линий
int tMixColor =25;
int numberPng = 0; // начало нумерации сохраняемых файлов png
int rNumb = 22; // расстояние для вывода номеров узлов
float alf = 0; // угол для печати номеров узлов
float dalf = QUARTER_PI;
int numbHelp = 0;
float xcentre = 0f;
float ycentre = 0f;
float pi90 = HALF_PI/(90.0*2);
float angleRot; // принимает значение -1 или +1 в зависимости 
                // от направления поворота
float scale = 1.02; // коэффициент масштабирования
int epsUnion = 30; // близость при объединении узлов правой клавишей
float velos = 2; // начальная скорость
int numbFly = 0;

PFont font; // создадим фонт (подключается через меню "Инструменты"
PImage imgHelp; // создадим файл для  help

float[][] cn = new float [nn_max][2]; // coord nodes - координаты узлов
float[][] vn = new float [nn_max][2]; // velosity nodes - скорости узлов
int[] nodConnect = new int [nn_max]; // матрица связности узлов

float Xstep;
float Ystep;

color hyparColor = 200; // значение B для оттенков синего

float randomFly =1.0;

void setup () {
  //size (2000, 1400, P2D); // по умолчанию Java2D - медленнее
  size (1200, 800); // на сервере P2D не пашет
  background(240);
  smooth (); // сглаживание
  noStroke (); // выключаем обводку
  frameRate (10); // сколько раз в секунду вызывается draw

  //font = loadFont("TimesNewRomanPSMT-20.vlw"); // загрузим шрифт Times

  font = loadFont("ArialMT-20.vlw"); // загрузим шрифт Arial
  textFont(font, 24); // установим размер шрифта

  // Загрузим страницу help (imgHyparHelp).
  // Это делается только в setup.

  imgHelp = loadImage ("imgHyparHelp.png");
  
  //cn[0][0] = 100.0;
  //cn[0][1] = 100.0;
  //nn++;
  //drawNode (cn, nn, dn, 0); // не видит массив через параметры
  //println (cn[0][0]);
  
}

void draw() {

  if (bNodes) {
    drawAllNodes (cn, nn, dn, #FF0000); // красные узлы - цвет берем из инструментов
    bNodes = false;
  }

  if (bPaint) {
    background(240);
    strokeWeight (tLine);
    stroke(0);
    drawHypar (cn, nn, numPol, numDiv); // Гипар
    bPaint = false;
  }

  if (bFree) {
    background(240);
    nn = 0;
    bFree = false;
  }

  if (bHelp) image(imgHelp, 0, 0);
  
  if (mousePressed && mouseButton == RIGHT && bEdit)
  { // совмещение узлов

    for (int i = 0; i < nn; i++) 
      if (dist (mouseX, mouseY, cn[i][0], cn[i][1]) < epsUnion) { 
        cn[i][0] = mouseX;
        cn[i][1] = mouseY;
    }
    
    background(240);
    strokeWeight (tLine);
    stroke(0);

    drawAllNodes (cn, nn, dn, 255);

    if (bContinly && !bBases) drawHypar (cn, nn, numPol, numDiv);
    if (bBases && !bContinly) drawOutline (cn, nn, dn);
  }
  
  // свободный полет
  if (bFly && (numbFly > 1) && !bFlyRandom && !bFlayRandConnect) flyFree (cn, vn, nn, dn);
  
  // свободный полет со случайными скоростями без учета близости
  if (bFly && (numbFly > 1) && bFlyRandom && !bFlayRandConnect) flyFreeRandom (cn, vn, nn, dn);
  
  // полёт со связанными узлами и  случайными скоростями 
  if (bFly && (numbFly > 1) && !bFlyRandom && bFlayRandConnect) flyConnect (cn, vn, nn, dn);    

  if (bFly && (numbFly > 1)) {
    
    // общие отрисовки при полете в разных режимах
    
    background(240);
    strokeWeight (tLine);
    stroke(0);

    if (bContinly && !bBases) drawHypar (cn, nn, numPol, numDiv);
    if (bBases && !bContinly) drawOutline (cn, nn, dn);
    
    //drawAllNodes (cn, nn, dn, 255);
    drawAllNodes (cn, nn, dn,  #5253C6); // фиолетовые узлы
   
  }  
}

void mousePressed () {

  if (bHelp) return; // не реагируем на мышь в режиме помощи

  //if (mousePressed && (mouseButton == LEFT && bAdd)) addNode (cn, nn, dn); // так не работает
  if (mousePressed && (mouseButton == LEFT && bAdd)) addNode ();
  if (mousePressed && mouseButton == LEFT && bEdit) bPress = true;
  if (bEdit && bFind && bPress) bAdd = false;

  if (mousePressed && (mouseButton == LEFT && bDelete)) {

    // найдем узел в районе щелчка
    
    numFind = findNode (cn, nn, mouseX, mouseY);
    
    // удаляем узел numFind
    if (numFind != -1) deleteNumFind (cn, numFind);
    
    background(240);
    strokeWeight (tLine);
    stroke(0);

    drawAllNodes (cn, nn, dn, 255);

    if (bContinly) drawHypar (cn, nn, numPol, numDiv);
    if (bBases) drawOutline (cn, nn, dn);
  }
  
}

void mouseReleased() {

  if (mouseButton == LEFT && bEdit) bPress = false;
  if (mouseButton == RIGHT && bEdit) bPress = false;
}

void mouseMoved () {

  if (bEdit && !bPress) { // при перемещении мыши без нажатия клавиши
    // выделяем узлы красным в близости eps,
    // при выходе из узла - белым

    if (bFind && dist (mouseX, mouseY, cn[numFind][0], cn[numFind][1]) >= eps)
      drawNode (cn, numFind, dn, 255);  // если вышли из узла - рисуем белый узел
      
    for (int i = 0; i < nn; i++) {
      if (dist (mouseX, mouseY, cn[i][0], cn[i][1]) < eps) { // попали на узел -
        drawNode (cn, i, dn, #FF0000);                       // рисуем красный
        bFind = true;
        numFind = i; // при удалении при щелчке не этот блок не вызывается
        break; // без break работает некорректно
      } else if (bFind && !bPress) bFind = false;
    }
  }
}

void mouseDragged() { // вызывается при перемещении мыши и нажатой клавише

  if (bEdit && bFind && bPress && !bDelete) {
    // перемещаем выбранный узел и перерисовываем
    cn[numFind][0] = float(mouseX);
    cn[numFind][1] = float(mouseY);

    background(240);
    strokeWeight (tLine);
    stroke(0);

    drawAllNodes (cn, nn, dn, 255);

    if (bContinly && !bBases) drawHypar (cn, nn, numPol, numDiv);
    if (bBases && !bContinly) drawOutline (cn, nn, dn);
  }

  if (bRotate)
  {
    // вращаем при каждом вызове draw

    //float yStep = (pmouseY - mouseY);
    //angleRot = asin (yStep/dist (xcentre, ycentre, mouseX, mouseY))/10.0;

    int mouseYstep = pmouseY - mouseY;

    if (mouseYstep > 0) angleRot = -pi90;
    if (mouseYstep < 0) angleRot = pi90;

    rotateHypar (cn, nn);

    background(240);
    strokeWeight (tLine);
    stroke(0);

    drawAllNodes (cn, nn, dn, 255);

    if (bContinly && !bBases) drawHypar (cn, nn, numPol, numDiv);
    if (bBases && !bContinly) drawOutline (cn, nn, dn);

    fill (#26FC5A);
    ellipse (xcentre, ycentre, 25, 25);
  }

  if (bMoving)
  {
    Xstep = float (mouseX - pmouseX);
    Ystep = float (mouseY - pmouseY);
    for (int i = 0; i < nn; i++) {
      cn[i][0] += Xstep;
      cn[i][1] += Ystep;
    }
    
    background(240);
    strokeWeight (tLine);
    stroke(0);

    drawAllNodes (cn, nn, dn, 255);

    if (bContinly && !bBases) drawHypar (cn, nn, numPol, numDiv);
    if (bBases && !bContinly) drawOutline (cn, nn, dn);
  }


  if (bTension)
  {

    int mouseXstep = mouseX - pmouseX;
    float myscale = 1.0;

    if (mouseXstep > 0) myscale = scale;
    if (mouseXstep < 0) myscale = 2.0 - scale;

    for (int i = 0; i < nn; i++) {
      cn[i][0] = (cn[i][0] - xcentre) * myscale + xcentre;
      cn[i][1] = (cn[i][1] - ycentre) * myscale + ycentre;
    }

    background(240);
    strokeWeight (tLine);
    stroke(0);

    drawAllNodes (cn, nn, dn, 255);

    if (bContinly && !bBases) drawHypar (cn, nn, numPol, numDiv);
    if (bBases && !bContinly) drawOutline (cn, nn, dn);

    fill (#26FC5A);
    ellipse (xcentre, ycentre, 25, 25);
  }
  
  if (bFly) {
    // здесь вычислим начальные скорости
    
    Xstep = float (mouseX - pmouseX);
    Ystep = float (mouseY - pmouseY); 
    
    // начальные скорости
    for (int i = 0; i < nn; i++) {
      vn[i][0] = velos * Xstep;
      vn[i][1] = velos * Ystep;
    }
    
    if (bFlayRandConnect) {
      // сформируем матрицу связности
      
      for (int i = 0; i < nn; i++) nodConnect [i] = -1;
       
      for (int i = 0; i < nn-1; i++) {
        if (nodConnect[i]==-1) {
          for (int j = i+1; j < nn; j++) {
            if ((nodConnect[j]==-1) && dist (cn[i][0], cn[i][1], cn[j][0], cn[j][1]) < 3) {
              nodConnect [i] = i;
              nodConnect [j] = i;
            }
          }
        }
      }
    }
    
    //for (int i = 0; i < nn; i++) println (nodConnect [i]);
    //println();
    
    numbFly++;
    
  }
  
}

void keyPressed () {

  //bAnyKeyPress = true;

  if (key=='a') bAdd = !bAdd;
  if (bAdd) {
    bEdit = false;
    bDelete = false;
    bRotate = false;
    bMoving = false;
    bTension = false;
    bFly = false;
    bFlyRandom = false;
    bFlayRandConnect = false;
  }

  if (key=='b') bBases = !bBases;
  if (bBases) bContinly = false;

  if (key=='c') bContinly = !bContinly;
  if (bContinly) bBases = false;

  if (key=='n') bNodes = true;

  if (key=='e') bEdit = !bEdit;
  if (bEdit)
  {
    bAdd = false;
    bDelete = false;
    bRotate = false;
    bMoving = false;
    bTension = false;
    bFly = false;
    bFlyRandom = false;
    bFlayRandConnect = false;
  }

  if (key=='p') bPaint = true;

  if (key=='f') bFree = true;

  if (key=='o') {
    bColorHyp = !bColorHyp;
    bBlack = false;
    bColorHyparRand = false;
  }

  if (key=='k') {
    bBlack = !bBlack;
    bColorHyp = false;
  }

  if (key=='i') bImageSave = true;
  if (bImageSave) {
    numberPng++;

    //String imgName = "HyparPic"+ str(numberPng) + ".png";
    //saveFrame(imgName);

    saveFrame("Pict/HyparPic####.png"); // #### - случайный выбор номера файла
    bImageSave = false;
  }

  if (key=='x') bMixture = !bMixture;

  if (key=='d') bDelete = !bDelete;
  if (bDelete) {
    bEdit = false;
    bAdd = false;
    bRotate = false;
    bMoving = false;
    bTension = false;
    bFly = false;
    bFlyRandom = false;
    bFlayRandConnect = false;
  }

  if (key=='m') bNumbers = !bNumbers;

  if (key=='h')
  {
    bHelp = true;
    numbHelp++;
  }

  //if (bHelp)) saveFrame("imgBeforeHelp.png"); // это не нужно - перерисовываем
  //if (bAnyKeyPress && (numbHelp > 1))

  if (key=='h' && (numbHelp > 1))

  {

    // удаляем страницу help и восстанавливаем экран

    //bAnyKeyPress = false;
    bHelp = false;
    numbHelp = 0;

    //image("imgBeforeHelp.png", 0, 0); // а тут проблемы
    // экран надо восстановить перерисовкой

    background(240);
    strokeWeight (tLine);
    stroke(0);

    if (bNodes || bAdd) drawAllNodes (cn, nn, dn, 255);
    if (bContinly && !bBases) drawHypar (cn, nn, numPol, numDiv);
    if (bBases && !bContinly) drawOutline (cn, nn, dn);
  }

  if (key=='r') bRotate = !bRotate;
  if (bRotate && (nn >0 ))
  {
    bAdd= false;
    bEdit = false;
    bDelete = false;
    bMoving = false;
    bTension = false;
    bFly = false;

    angleRot = 0f;

    // ищем центр тяжести векторного изображения

    center (cn, nn);

    // далее код в mouseDragged
  }

  if (key=='v') bMoving = !bMoving;
  if (bMoving)
  {
    bAdd= false;
    bEdit = false;
    bDelete = false;
    bRotate = false;
    bTension = false;
    bFly = false;

    // далее код в mouseDragged
  }

  if (key=='t')  bTension = !bTension;
  if (bTension)
  {
    bAdd= false;
    bEdit = false;
    bDelete = false;
    bRotate = false;
    bMoving = false;
    bFly = false;

    center (cn, nn);

    // далее код в в mouseDragged
  }
  
  if (key=='y')  bFly = !bFly;
  if (bFly)
  {
    bAdd= false;
    bEdit = false;
    bDelete = false;
    bRotate = false;
    bMoving = false;
    bTension = false;
    
    numbFly = 0;
    
    // далее код в  draw и в mouseDragged
  }
  
  if (key=='z') bColorHyparRand =!bColorHyparRand;
  if (bColorHyparRand) bColorHyp = false;
  
  if (key=='u') bFlyRandom = !bFlyRandom;
  if (bFlyRandom) {
    bFly = true;
    bAdd= false;
    bEdit = false;
    bDelete = false;
    bRotate = false;
    bMoving = false;
    bTension = false;
    bFlayRandConnect = false;
    
    numbFly = 0; 
  }  
  
  if (key=='j') bFlayRandConnect = !bFlayRandConnect;
  if (bFlayRandConnect) {
    bFly = true;
    bAdd= false;
    bEdit = false;
    bDelete = false;
    bRotate = false;
    bMoving = false;
    bTension = false;
    bFlyRandom = false;
    
    numbFly = 0; 
  }  
  
}

//void addNode (float c[][], int n, int d) { // добавляем один узел и рисуем все узлы
  
//  cn[n][0] = float(mouseX);
//  cn[n][1] = float(mouseY);

//  drawNode (c, n, d, 0);
//  n ++;
  
//  //printArray (cn); // выдает ерунду
//  //println (nn);
//}

void addNode () { // добавляем один узел и рисуем все узлы
  
  cn[nn][0] = float(mouseX);
  cn[nn][1] = float(mouseY);

  drawNode (cn, nn, dn, 0);
  nn = nn + 1;
 
}

void drawNode (float[][] c, int numberNote, int d, int mycolor)
{
  fill(mycolor); // должен стоять до операторов рисования
  ellipse (int(c[numberNote][0]), int(c[numberNote][1]), d, d);
}

void drawAllNodes (float[][] c, int n, int d, int mycolor)
{

  for (int i = 0; i < n; i++) drawNode (c, i, d, mycolor);

  if (bNumbers) writeNumbers (c, n);
}

void drawOutline (float[][] c, int n, int d) {
  // Соединить все узлы в замкнутый контур. Перерисовка с узлами.
  // d - диаметр точек.
  // В описании обратить внимание на правильный перебор узлов для рисования линий.

  if (n<1) return;

  background(240);

  for (int i = 0; i < n-1; i++) {
    drawNode (c, i, d, 255); // color=255 белые узлы
    line (int(c[i][0]), int(c[i][1]), int(c[i+1][0]), int(c[i+1][1]));
  }
  drawNode (c, n-1, d, 255);
  line (int(c[n-1][0]), int(c[n-1][1]), int(c[0][0]), int(c[0][1]));

  if (bNumbers) writeNumbers (cn, nn);
}

void drawOnlyLine (float[][] c, int n) { // Отрисовать только линии.

  if (n<1) return;

  for (int i = 0; i < n-1; i++) {
    line (int(c[i][0]), int(c[i][1]), int(c[i+1][0]), int(c[i+1][1]));
  }
  line (int(c[n-1][0]), int(c[n-1][1]), int(c[0][0]), int(c[0][1]));
}

void drawHypar (float[][] c, int n, int nPol, int nDiv) { // Рисуем гипары.
  // Входной массив c - это координаты узлов в количестве n.
  // nPol - кол-во вложенных полигонов при смещении на 1/nDiv от длины стороны.

  if (n < 1) return;

  float[][] one = new float [nn_max][2]; // рабочие массивы
  float[][] two = new float [nn_max][2];

  float colR = 0;
  float colG = 0;
  float colB = 0;

  float alfa = 300;

  if (bBlack) {
    colR = 0;
    colG = 0;
    colB = 0;
  };

  if (bColorHyparRand && !bMixture) {
    colR = random(255);
    colG = random(255);
    colB = random(255);
  };

  arrayCopy(c, 0, one, 0, n);

  float t = 1.0/nDiv;

  for (int k = 0; k < nPol-1; k++) {

    if (bColorHyparRand && bMixture) {
      colR = random(255);
      colG = random(255);
      colB = random(255);
    };

    if (bColorHyparRand) {

      strokeWeight(tLineColor);
      if (bMixture) strokeWeight(tMixColor);
      alfa = map (k, 0, nPol-1, 300, 0);
      stroke (colR, colG, colB, alfa);
    };

    if (bBlack) {
      strokeWeight(tLine);
      stroke (colR, colG, colB, 300);
    };
    
     if (bColorHyp) {
     strokeWeight(tLineColor);
     alfa = map (k, 0, nPol-1, 130, 0);
     stroke (20, 20, hyparColor, alfa);
   };
   
    drawOnlyLine (one, n); // рисуем исходный многоугольник по массиву one

    for (int i = 0; i < n-1; i++) { // построение вложенного многоугольника
      two[i][0] = one[i][0] + (t*(one[i+1][0] - one[i][0]));
      two[i][1] = one[i][1] + (t*(one[i+1][1] - one[i][1]));

    }
    // сторона с первым и последним узлами
    two[n-1][0] = one[n-1][0] + (t*(one[0][0] - one[n-1][0]));
    two[n-1][1] = one[n-1][1] + (t*(one[0][1] - one[n-1][1]));

    arrayCopy(two, 0, one, 0, n); // копируем two в one для рисования
                                  // в начале цикла по вложенным многоугольникам
  }
}

void  deleteNumFind (float[][] c, int numDel) {

  for (int i = numDel; i < nn; i++) {
    c[i][0] = c[i+1][0];
    c[i][1] = c[i+1][1];
  }
  nn--;
}

void writeNumbers (float[][] c, int n)
{

  //fill (0); // черные цифры
  fill (#FF0000); // красные цифры

  for (int i = 0; i < n; i++) {

    alf = random(7) * dalf;
    text(str(i), int(c[i][0]) + rNumb * cos(alf), int(c[i][1]) + rNumb * sin(alf));
  }
}

void rotateHypar (float[][] c, int n)
{
  // при вращении фигура плывет - вот что значит целые координаты узлов
  if (n < 1) return;

  //X = (x — x0) * cos(alpha) — (y — y0) * sin(alpha) + x0;
  //Y = (x — x0) * sin(alpha) + (y — y0) * cos(alpha) + y0;
  // angleRot, xcentre = 0f, ycentre = 0f

  for (int i = 0; i < n; i++) {

    float newX = (c[i][0]  - xcentre) * cos(angleRot) - (c[i][1] - ycentre) * sin(angleRot) + xcentre;
    float newY = (c[i][0]  - xcentre) * sin(angleRot) + (c[i][1] - ycentre) * cos(angleRot) + ycentre;
    c[i][0] = newX;
    c[i][1] = newY;
    
  }
}

void center (float[][] c, int n)
{
  if (n < 1) return;

  xcentre = 0f;
  ycentre = 0f;
  for (int i = 0; i < n; i++) xcentre +=  c[i][0];
  for (int i = 0; i < n; i++) ycentre +=  c[i][1];
  xcentre /= float (n);
  ycentre /= float (n);
}

void unionNodes (float[][] cn, int i, int j)
{
  if (dist (cn[i][0], cn[i][1], cn[j][0], cn[j][1]) < 10) {
      cn[j][0] = cn[i][0];
      cn[j][1] = cn[i][1];
  }
}

void unionVelos (float[][] vn, float[][] cn, int i, int j)
{
  if (dist (cn[i][0], cn[i][1], cn[j][0], cn[j][1]) < 10) {
      vn[j][0] = vn[i][0];
      vn[j][1] = vn[i][1];
  }
}

void flyFree (float cn[][], float vn[][], int nn, int dn) {
  
  // свободный полет
    
  for (int i = 0; i < nn; i++) { // перемещение       
    cn[i][0] = cn[i][0] + vn[i][0];
    cn[i][1] = cn[i][1] + vn[i][1];
  }
  
  for (int i = 0; i < nn; i++) { // анализ соприкосновения
  
    if ( cn[i][0] < 0.5 * dn) {
      cn[i][0] = 0.5 * dn;
      vn[i][0] = -vn[i][0];
    }
    if ( cn[i][0] > (width - 0.5 * dn)) {
      cn[i][0] = width - 0.5 * dn;
      vn[i][0] = -vn[i][0];
    } 
    if ( cn[i][1] < 0.5 * dn) {
      cn[i][1] = 0.5 * dn;
      vn[i][1] = -vn[i][1];
    }
    if ( cn[i][1] > (height - 0.5 * dn)) {
      cn[i][1] = height - 0.5 * dn;
      vn[i][1] = -vn[i][1];
    }      
  }    
}

void flyFreeRandom  (float cn[][], float vn[][], int nn, int dn) {
  
  // свободный полет со случайными скоростями
  
  for (int i = 0; i < nn; i++) { // перемещение       
    cn[i][0] = cn[i][0] + vn[i][0];
    cn[i][1] = cn[i][1] + vn[i][1];
  }
  for (int i = 0; i < nn; i++) { // анализ соприкосновения
    if ( cn[i][0] < 0.5 * dn) {
      cn[i][0] = 0.5 * dn;
      randomFly = random(0.5, 1.01);
      vn[i][0] = -vn[i][0] * randomFly;
    }
    if ( cn[i][0] > (width - 0.5 * dn)) {
      cn[i][0] = width - 0.5 * dn;
      randomFly = random(0.5, 1.01);
      vn[i][0] = -vn[i][0] * randomFly;
    } 
    
    if ( cn[i][1] < 0.5 * dn) {
      cn[i][1] = 0.5 * dn;
      randomFly = random(0.5, 1.01);
      vn[i][1] = -vn[i][1]* randomFly;
    }
    if ( cn[i][1] > (height - 0.5 * dn)) {
      cn[i][1] = height - 0.5 * dn;
      randomFly = random(0.5, 1.01);
      vn[i][1] = -vn[i][1]* randomFly;
    } 
  }
}

void flyConnect (float cn[][], float vn[][], int nn, int dn) {
  
  // полет со связанными узлами

  for (int i = 0; i < nn; i++) { // перемещаем все узлы
    cn[i][0] = cn[i][0] + vn[i][0];
    cn[i][1] = cn[i][1] + vn[i][1];
  };
  
  for (int i = 0; i < nn; i++) { // анализ соприкосновения после
                                 // перемещения и пересчет скоростей
                                 
      //--------------------------------------------------------
      if ( cn[i][0] < 0.5 * dn) { // анализ на контакт с осью 0Y
        
          cn[i][0] = 0.5 * dn; // возвращаем на границу при контакте
          
          if (nodConnect[i]==-1) { // узел свободен 
            randomFly = random(0.8, 1.1);
            vn[i][0] = -vn[i][0] * randomFly;
          };
        
          if (nodConnect[i]>=0) { // узел связан
            // считаем для первого связанного узла случайную скорость
            randomFly = random(0.8, 1.1);
            vn[i][0] = -vn[i][0] * randomFly;
          } 
          
        }  // завершение анализа на контакт с осью 0Y  
       
      //--------------------------------------------------------
      if ( cn[i][0] > (width - 0.5 * dn)) { // анализ на контакт с правой стороной окна
        
        cn[i][0] = width - 0.5 * dn;  // возвращаем на границу при контакте
 
        if (nodConnect[i]==-1) { // узел свободен
          randomFly = random(0.8, 1.1);
          vn[i][0] = -vn[i][0] * randomFly;
        };
        
        if (nodConnect[i]>=0) { // узел связан
          // считаем для первого связанного узла случайную скорость
          randomFly = random(0.8, 1.1);
          vn[i][0] = -vn[i][0] * randomFly;
        } 
        
      }  // завершение анализа на контакт с правой стороной окна
      
      //--------------------------------------------------------
      if ( cn[i][1] < 0.5 * dn) { // анализ на контакт с осью 0X
        
        cn[i][1] = 0.5 * dn; // возвращаем на границу при контакте

        if (nodConnect[i]==-1) { // узел свободен
          randomFly = random(0.8, 1.1);
          vn[i][1] = -vn[i][1] * randomFly;
        };
        
        if (nodConnect[i]>=0) { // узел связан
          // считаем для первого связанного узла случайную скорость
          randomFly = random(0.8, 1.1);
          vn[i][1] = -vn[i][1] * randomFly;
        } 
        
      }  // завершение анализа на контакт с осью 0X 
     
      //--------------------------------------------------------
      if ( cn[i][1] > (height - 0.5 * dn)) { // анализ на контакт с нижней стороной окна
        
        cn[i][1] = height - 0.5 * dn;  // возвращаем на границу при контакте

        if (nodConnect[i]==-1) { // узел свободен
          randomFly = random(0.8, 1.1);
          vn[i][1] = -vn[i][1] * randomFly;
        };
        
        if (nodConnect[i]>=0) { // узел связан
          // считаем для первого связанного узла случайную скорость
          randomFly = random(0.8, 1.1);
          vn[i][1] = -vn[i][1] * randomFly;
        } 
        
      }  // завершение анализа на контакт с нижней стороной окна
      
    } // конец цикла по узлам
    
    // корректировка положения и скоростей 
    // связанных узлов по первому узлу в группе
    
    for (int i = 0; i < nn; i++) 
      if (nodConnect[i] >= 0) 
        for (int j = i; j < nn; j++) // надо перебирать все узлы
          if (nodConnect[j] == i) { 
            cn[j][0] = cn[i][0];
            cn[j][1] = cn[i][1];
            vn[j][0] = vn[i][0];
            vn[j][1] = vn[i][1];
          }        
          
}

int findNode (float c[][], int n, int x, int y) 
{
  int numberFind = -1; // если узел не найден
  for (int i = 0; i < n; i++) {
      if (dist (x, y, c[i][0], c[i][1]) < eps) { // попали на узел
        numberFind = i;
        break;
      }; 
    };
  return numberFind;
}

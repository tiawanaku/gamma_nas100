//+------------------------------------------------------------------+
//| GammaLevels.mq5                                                  |
//| Dibuja niveles GEX (NDX) en el grafico del CFD NAS100/US100.     |
//| Introduce los niveles en puntos NDX y el offset CFD-NDX;         |
//| el indicador los convierte y muestra el regimen de gamma.        |
//| Un nivel en 0 no se dibuja.                                      |
//+------------------------------------------------------------------+
#property copyright "gamma_nas100"
#property version   "1.00"
#property indicator_chart_window
#property indicator_plots 0

input double InpOffset     = 24.0;     // Offset (precio CFD - precio NDX)
input double InpFlip       = 26670.0;  // Flip / Zero Gamma (NDX)
input double InpCallWall   = 26675.0;  // Call Wall (NDX)
input double InpPutWall    = 26520.0;  // Put Wall (NDX)
input double InpMoveHigh   = 26731.0;  // Techo del movimiento implicito (NDX)
input double InpMoveLow    = 26429.0;  // Piso del movimiento implicito (NDX)
input double InpNode1      = 26900.0;  // Nodo extra 1 (NDX)
input double InpNode2      = 26750.0;  // Nodo extra 2 (NDX)
input double InpNode3      = 26400.0;  // Nodo extra 3 (NDX)
input double InpZoneWidth  = 10.0;     // Media anchura de la zona (puntos CFD)
input bool   InpShowZones  = true;     // Sombrear zonas de Call/Put Wall

const string PREFIX = "GEX_";

struct Level { double ndx; string label; color clr; ENUM_LINE_STYLE style; int width; };
Level g_levels[];

//+------------------------------------------------------------------+
void AddLevel(double ndx, string label, color clr, ENUM_LINE_STYLE style, int width)
  {
   if(ndx <= 0) return;
   int n = ArraySize(g_levels);
   ArrayResize(g_levels, n + 1);
   g_levels[n].ndx = ndx; g_levels[n].label = label; g_levels[n].clr = clr;
   g_levels[n].style = style; g_levels[n].width = width;
  }

//+------------------------------------------------------------------+
void DrawLevel(int i, datetime t)
  {
   double price = g_levels[i].ndx + InpOffset;
   string line  = PREFIX + "L" + IntegerToString(i);
   string text  = PREFIX + "T" + IntegerToString(i);
   string desc  = StringFormat("%s  %.1f  (NDX %.0f)", g_levels[i].label, price, g_levels[i].ndx);

   if(ObjectFind(0, line) < 0) ObjectCreate(0, line, OBJ_HLINE, 0, 0, price);
   ObjectSetDouble(0, line, OBJPROP_PRICE, price);
   ObjectSetInteger(0, line, OBJPROP_COLOR, g_levels[i].clr);
   ObjectSetInteger(0, line, OBJPROP_STYLE, g_levels[i].style);
   ObjectSetInteger(0, line, OBJPROP_WIDTH, g_levels[i].width);
   ObjectSetInteger(0, line, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, line, OBJPROP_BACK, true);
   ObjectSetString(0, line, OBJPROP_TEXT, desc);

   if(ObjectFind(0, text) < 0) ObjectCreate(0, text, OBJ_TEXT, 0, t, price);
   ObjectMove(0, text, 0, t, price);
   ObjectSetString(0, text, OBJPROP_TEXT, desc);
   ObjectSetInteger(0, text, OBJPROP_COLOR, g_levels[i].clr);
   ObjectSetInteger(0, text, OBJPROP_FONTSIZE, 8);
   ObjectSetInteger(0, text, OBJPROP_ANCHOR, ANCHOR_RIGHT_LOWER);
   ObjectSetInteger(0, text, OBJPROP_SELECTABLE, false);
  }

//+------------------------------------------------------------------+
void DrawZone(string name, double ndx, color clr, datetime t0, datetime t1)
  {
   if(!InpShowZones || ndx <= 0) return;
   double c = ndx + InpOffset;
   string obj = PREFIX + name;
   if(ObjectFind(0, obj) < 0) ObjectCreate(0, obj, OBJ_RECTANGLE, 0, t0, c + InpZoneWidth, t1, c - InpZoneWidth);
   ObjectMove(0, obj, 0, t0, c + InpZoneWidth);
   ObjectMove(0, obj, 1, t1, c - InpZoneWidth);
   ObjectSetInteger(0, obj, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, obj, OBJPROP_FILL, true);
   ObjectSetInteger(0, obj, OBJPROP_BACK, true);
   ObjectSetInteger(0, obj, OBJPROP_SELECTABLE, false);
  }

//+------------------------------------------------------------------+
void Redraw()
  {
   datetime now = TimeCurrent();
   datetime t   = now + PeriodSeconds() * 8;           // etiquetas a la derecha
   datetime t0  = iTime(_Symbol, PERIOD_D1, 0);         // inicio del dia
   if(t0 == 0) t0 = now - 86400;

   for(int i = 0; i < ArraySize(g_levels); i++) DrawLevel(i, t);
   DrawZone("ZCall", InpCallWall, C'20,70,20', t0, t);
   DrawZone("ZPut",  InpPutWall,  C'80,20,20', t0, t);

   // Regimen
   double bid  = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double flip = InpFlip + InpOffset;
   string regime = "Flip no definido";
   if(InpFlip > 0)
      regime = (bid >= flip) ? "GAMMA POSITIVA -> rango / fade de extremos"
                             : "GAMMA NEGATIVA -> tendencia / no hacer fade";
   Comment(StringFormat("GEX  |  Precio %.1f  |  Flip CFD %.1f  |  %s\nOffset CFD-NDX: %+.1f  (medir a diario)",
                        bid, flip, regime, InpOffset));
   ChartRedraw();
  }

//+------------------------------------------------------------------+
int OnInit()
  {
   ArrayResize(g_levels, 0);
   AddLevel(InpMoveHigh, "Techo del movimiento", clrMediumPurple, STYLE_DOT,       1);
   AddLevel(InpCallWall, "CALL WALL",            clrLime,         STYLE_SOLID,     2);
   AddLevel(InpFlip,     "FLIP / ZERO GAMMA",    clrGold,         STYLE_DASH,      2);
   AddLevel(InpPutWall,  "PUT WALL",             clrRed,          STYLE_SOLID,     2);
   AddLevel(InpMoveLow,  "Piso del movimiento",  clrMediumPurple, STYLE_DOT,       1);
   AddLevel(InpNode1,    "Nodo",                 clrSilver,       STYLE_DASHDOTDOT,1);
   AddLevel(InpNode2,    "Nodo",                 clrSilver,       STYLE_DASHDOTDOT,1);
   AddLevel(InpNode3,    "Nodo",                 clrSilver,       STYLE_DASHDOTDOT,1);
   Redraw();
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   ObjectsDeleteAll(0, PREFIX);
   Comment("");
  }

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total, const int prev_calculated, const int begin, const double &price[])
  {
   Redraw();
   return(rates_total);
  }
//+------------------------------------------------------------------+

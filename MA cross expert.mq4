//+------------------------------------------------------------------+
//|                                                     MA cross.mq4 |
//|                                                                  |
//|                                       https://t.me/amin_beheshti |
//+------------------------------------------------------------------+

#property version   "1.00"
#property strict
#property description " this is comment"
#include <stdlib.mqh>

//--- fast ma settings
input string Fast_MA_settings = "---------------- Fast_MA_settings  ------------------";
input int Fast_MA_Period = 7;
input ENUM_MA_METHOD Fast_MA_Method = MODE_SMA;
input ENUM_APPLIED_PRICE Fast_MA_Applied = PRICE_CLOSE;
//--- slow ma settings
input string Slow_MA_settings = "---------------- Slow_MA_settings  ------------------";
input int Slow_MA_Period = 21;
input ENUM_MA_METHOD Slow_MA_Method = MODE_SMA;
input ENUM_APPLIED_PRICE Slow_MA_Applied = PRICE_CLOSE;

//--- input parameters
input string Trade_settings = "---------------- Trade_settings  ------------------";
input double   LotSize=0.01;
input int      StopLoss=20; 
input int      TakeProfit=50;
input int      Slipage = 30;  // slipage (in points)
input ENUM_TIMEFRAMES timeframe = PERIOD_H1;
input int      MagicNumber = 1111;
input string  password = "";  // Please Enter PassWord

double pips = 0;
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
//---

   if(_Digits == 5 || _Digits == 3)
      pips = _Point * 10;
   else 
      pips = _Point;
   
   #include <Checks.mqh>
   
   Comment("The EA Successfully Loaded");
   
//---
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//---
   
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
//---
   CheckForSignal();

  }
//+------------------------------------------------------------------+
//|  CheckForSignal                                                  |
//+------------------------------------------------------------------+
void CheckForSignal()
{
   static datetime candleTime = 0;
   if(candleTime != iTime(_Symbol,timeframe,0))
   {
      double FastMa_1 = iMA(_Symbol,timeframe,Fast_MA_Period,0,Fast_MA_Method,Fast_MA_Applied,1);
      double FastMa_2 = iMA(_Symbol,timeframe,Fast_MA_Period,0,Fast_MA_Method,Fast_MA_Applied,2);
      
      double SlowMa_1 = iMA(_Symbol,timeframe,Slow_MA_Period,0,Slow_MA_Method,Slow_MA_Applied,1);
      double SlowMa_2 = iMA(_Symbol,timeframe,Slow_MA_Period,0,Slow_MA_Method,Slow_MA_Applied,2);
      
      if(FastMa_1 > SlowMa_1 && FastMa_2 < SlowMa_2)
         EnterTrade(OP_BUY);
      else if(FastMa_1 < SlowMa_1 && FastMa_2 > SlowMa_2)
         EnterTrade(OP_SELL);
         
      //--- candle time reset
      candleTime = iTime(_Symbol,timeframe,0);
   }
     
}
//+------------------------------------------------------------------+
//|  EnterTrade                                                      |
//+------------------------------------------------------------------+
void EnterTrade(int order_type)
{
   int err;
   double sl=0 , tp=0 , price = 0;
   color order_color = 0;
   
   if(order_type == OP_BUY)
   {
      price = Ask;
      order_color = clrBlue;
   }
   else if(order_type == OP_SELL)
   {
      price = Bid;
      order_color = clrRed;
   }
   
   
   
   
   int ticket = OrderSend(_Symbol,order_type,LotSize,price,Slipage,0,0,"Ma_Expert",MagicNumber,0,order_color);
   
   if(ticket > -1)
   {
      if(OrderSelect(ticket,SELECT_BY_TICKET))
      {
         if(order_type == OP_BUY)
         {
            sl = OrderOpenPrice() - StopLoss * pips;
            tp = OrderOpenPrice() + TakeProfit * pips;
         }
         else if(order_type == OP_SELL)
         {
            sl = OrderOpenPrice() + StopLoss * pips;
            tp = OrderOpenPrice() - TakeProfit * pips;
         
         }
   
         if(!OrderModify(ticket,OrderOpenPrice(),sl,tp,0,clrNONE))
         {
            err = GetLastError();
            Print("could not Modify position due to : ",err,"  ",ErrorDescription(err));

         }
               
      }
      else
      {
          err = GetLastError();
          Print("could not select position due to : ",err,"  ",ErrorDescription(err));
      }
   }
   else
   {
      err = GetLastError();
      Print("could not open position due to : ",err,"  ",ErrorDescription(err));
   }
   
}
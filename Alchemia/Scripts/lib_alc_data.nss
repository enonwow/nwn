#include "lib_alc_def"

string AlcEssName(int nEss)
{
    switch(nEss)
    {
        case ALC_ESS_VITAE:  return "Vitae";
        case ALC_ESS_MORTIS: return "Mortis";
        case ALC_ESS_IGNIS:  return "Ignis";
        case ALC_ESS_UMBRA:  return "Umbra";
        case ALC_ESS_FERRUM: return "Ferrum";
        case ALC_ESS_AETHER: return "Aether";
    }
    return "";
}

string AlcIngTag(int nIng)
{
    switch(nIng)
    {
        case 0:  return "alc_ing_wolfsbane";
        case 1:  return "alc_ing_bloodmoss";
        case 2:  return "alc_ing_gravelichen";
        case 3:  return "alc_ing_emberroot";
        case 4:  return "alc_ing_ghoulfat";
        case 5:  return "alc_ing_ravenfeather";
        case 6:  return "alc_ing_sulfur";
        case 7:  return "alc_ing_silverleaf";
        case 8:  return "alc_ing_mistcap";
        case 9:  return "alc_ing_bonedust";
        case 10: return "alc_ing_shackleiron";
        case 11: return "alc_ing_wraithwhisper";
        case 12: return "alc_ing_stagheart";
        case 13: return "alc_ing_pyreash";
        case 14: return "alc_ing_blackpitch";
    }
    return "";
}

string AlcIngName(int nIng)
{
    switch(nIng)
    {
        case 0:  return "Wilcza jagoda";
        case 1:  return "Krwawy mech";
        case 2:  return "Cmentarny porost";
        case 3:  return "Zarzacy korzen";
        case 4:  return "Tluszcz ghula";
        case 5:  return "Krucze pioro";
        case 6:  return "Siarka z kopalni";
        case 7:  return "Srebrnolist";
        case 8:  return "Grzyb mglisty";
        case 9:  return "Proch kostny";
        case 10: return "Opilki z kajdan";
        case 11: return "Szept zjawy";
        case 12: return "Serce jelenia";
        case 13: return "Popiol ze stosu";
        case 14: return "Czarna smola";
    }
    return "";
}

int AlcIngEssA(int nIng)
{
    switch(nIng)
    {
        case 0:  return ALC_ESS_MORTIS;
        case 1:  return ALC_ESS_VITAE;
        case 2:  return ALC_ESS_MORTIS;
        case 3:  return ALC_ESS_IGNIS;
        case 4:  return ALC_ESS_MORTIS;
        case 5:  return ALC_ESS_UMBRA;
        case 6:  return ALC_ESS_IGNIS;
        case 7:  return ALC_ESS_VITAE;
        case 8:  return ALC_ESS_UMBRA;
        case 9:  return ALC_ESS_MORTIS;
        case 10: return ALC_ESS_FERRUM;
        case 11: return ALC_ESS_AETHER;
        case 12: return ALC_ESS_VITAE;
        case 13: return ALC_ESS_IGNIS;
        case 14: return ALC_ESS_UMBRA;
    }
    return -1;
}

int AlcIngEssB(int nIng)
{
    switch(nIng)
    {
        case 0:  return ALC_ESS_AETHER;
        case 1:  return ALC_ESS_FERRUM;
        case 2:  return ALC_ESS_UMBRA;
        case 3:  return ALC_ESS_VITAE;
        case 4:  return ALC_ESS_FERRUM;
        case 5:  return ALC_ESS_AETHER;
        case 6:  return ALC_ESS_FERRUM;
        case 7:  return ALC_ESS_AETHER;
        case 8:  return ALC_ESS_VITAE;
        case 9:  return ALC_ESS_MORTIS;
        case 10: return ALC_ESS_FERRUM;
        case 11: return ALC_ESS_AETHER;
        case 12: return ALC_ESS_VITAE;
        case 13: return ALC_ESS_IGNIS;
        case 14: return ALC_ESS_UMBRA;
    }
    return -1;
}

int AlcIngEss(int nIng, int nEss)
{
    int nCnt = 0;
    if(AlcIngEssA(nIng) == nEss) nCnt++;
    if(AlcIngEssB(nIng) == nEss) nCnt++;
    return nCnt;
}

string AlcIngFlavor(int nIng)
{
    switch(nIng)
    {
        case 0:  return "Czarne jagody. Wilki omijaja je szerokim lukiem.";
        case 1:  return "Mech z pobojowisk. Pachnie zelazem i wilgocia.";
        case 2:  return "Porost zdarty z nagrobkow zapomnianych krolow.";
        case 3:  return "Korzen, ktory tli sie nawet po wyrwaniu z ziemi.";
        case 4:  return "Zolty, cuchnacy tluszcz. Lepiej nie pytac, skad pochodzi.";
        case 5:  return "Pioro kruka z szubienicy. Szepcze, gdy wieje wiatr.";
        case 6:  return "Zolty proszek, od ktorego pieka oczy.";
        case 7:  return "Blade liscie rosnace tylko w swietle ksiezyca.";
        case 8:  return "Grzyb z bagien. Zdaje sie rozmywac na brzegach.";
        case 9:  return "Zmielone kosci. Sypie sie jak szara maka.";
        case 10: return "Rdzawe opilki z kajdan wiezniow lochu.";
        case 11: return "Fiolka zimnej mgly zebranej z miejsca mordu.";
        case 12: return "Wciaz cieple, mimo ze wyciete tydzien temu.";
        case 13: return "Popiol z ostatniego stosu heretykow.";
        case 14: return "Gesta jak noc, lepka jak grzech.";
    }
    return "";
}

string AlcRecName(int nRec)
{
    switch(nRec)
    {
        case 0: return "Wywar Krwawnika";
        case 1: return "Skora z Kamienia";
        case 2: return "Smocza Krew";
        case 3: return "Calun Cienia";
        case 4: return "Napoj Grobowca";
        case 5: return "Szept Umyslu";
        case 6: return "Krwawa Furia";
        case 7: return "Oko Nocy";
        case 8: return "Wywar Oblakania";
    }
    return "";
}

string AlcRecDesc(int nRec)
{
    switch(nRec)
    {
        case 0: return "Rany zasklepiaja sie same. Regeneracja.";
        case 1: return "Skora twardnieje jak granit. Pancerz naturalny +4.";
        case 2: return "Zar w zylach. Ogniste obrazenia +1k6.";
        case 3: return "Cien wchlania sylwetke. Ukrycie 25%, Skradanie i Ukrywanie +8.";
        case 4: return "Smierc przestaje budzic lek. Odpornosc na negatywna energie 50%, na choroby.";
        case 5: return "Mysli stygna i klarownieja. Madrosc +4, Inteligencja +2.";
        case 6: return "Szal bitewny. Sila +4, Budowa +2, Pancerz -2.";
        case 7: return "Mrok staje sie przejrzysty. Widzenie w ciemnosci, Wypatrywanie +6.";
        case 8: return "Umysl zamkniety na szepty. Odpornosc na wplyw umyslu i strach.";
    }
    return "";
}

int AlcRecTier(int nRec)
{
    switch(nRec)
    {
        case 0: return 1;
        case 1: return 1;
        case 2: return 2;
        case 3: return 2;
        case 4: return 2;
        case 5: return 2;
        case 6: return 3;
        case 7: return 1;
        case 8: return 3;
    }
    return 1;
}

int AlcRecTox(int nRec)
{
    switch(nRec)
    {
        case 0: return 20;
        case 1: return 25;
        case 2: return 35;
        case 3: return 30;
        case 4: return 30;
        case 5: return 35;
        case 6: return 55;
        case 7: return 20;
        case 8: return 50;
    }
    return 20;
}

int AlcRecReq(int nRec, int nEss)
{
    switch(nRec)
    {
        case 0: return nEss == ALC_ESS_VITAE ? 4 : 0;
        case 1: return nEss == ALC_ESS_FERRUM ? 3 : (nEss == ALC_ESS_VITAE ? 1 : 0);
        case 2: return (nEss == ALC_ESS_IGNIS || nEss == ALC_ESS_VITAE) ? 2 : 0;
        case 3: return nEss == ALC_ESS_UMBRA ? 3 : (nEss == ALC_ESS_AETHER ? 1 : 0);
        case 4: return nEss == ALC_ESS_MORTIS ? 3 : (nEss == ALC_ESS_FERRUM ? 1 : 0);
        case 5: return nEss == ALC_ESS_AETHER ? 4 : 0;
        case 6: return (nEss == ALC_ESS_VITAE || nEss == ALC_ESS_MORTIS || nEss == ALC_ESS_IGNIS) ? 2 : 0;
        case 7: return nEss == ALC_ESS_UMBRA ? 2 : ((nEss == ALC_ESS_VITAE || nEss == ALC_ESS_AETHER) ? 1 : 0);
        case 8: return (nEss == ALC_ESS_MORTIS || nEss == ALC_ESS_UMBRA || nEss == ALC_ESS_AETHER) ? 2 : 0;
    }
    return 0;
}

int AlcRecReqSum(int nRec)
{
    int nSum = 0;
    int i;
    for(i = 0; i < ALC_ESS_COUNT; i++)
        nSum += AlcRecReq(nRec, i);
    return nSum;
}

string AlcRecReqText(int nRec)
{
    string sOut = "";
    int i;
    for(i = 0; i < ALC_ESS_COUNT; i++)
    {
        int nReq = AlcRecReq(nRec, i);
        if(nReq <= 0) continue;
        if(sOut != "") sOut += ", ";
        sOut += AlcEssName(i) + " x" + IntToString(nReq);
    }
    return sOut;
}

string AlcQualityName(int nQuality)
{
    if(nQuality >= 2) return "mistrzowski";
    return "zwykly";
}

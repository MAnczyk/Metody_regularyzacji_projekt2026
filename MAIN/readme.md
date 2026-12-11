# Porównanie metod regularyzacji i selekcji zmiennych w regresji liniowej

Projekt badawczy przeprowadzony w języku ***R*** analizujący i porównujący klasyczne i nowoczesne metody regularyzacji w modelach liniowych, pod kątem ich własności, dokładności estymacji współczynników modelu oraz skuteczności selekcji zmiennych.

W projekcie rozważamy różne scenariusze danych, w tym:

-   reżimy wymiarowe: ($n > p$ oraz $p > n$)

-   struktury korelacji

-   stopnie rzadkości sygnału (wektora współczynników modelu)

## Eksperymenty symulacyjne Monte Carlo (M=500)

Przyjmujemy model liniowy $Y=X\beta+\epsilon$ gdzie $X\sim\mathcal{N}(0,\Sigma)$, współczynniki niezerowe $\beta_j=\mathcal{U}(1,3)$, a wariancja szumu $\sigma^2$ jest skalowana dynamicznie, tak aby utrzymać stałe *SNR* (stosunek sygnału do szumu).

-   **Eksperyment A**: zmienna liczba zmiennych istotnych $p_s$ przy ustalonym $p=100$ i $n=200$, zmienne $X_i$ są niezależne

-   **Eksperyment B**: zmienne $p_s$ przy ustalonym $p=100$ i $n=200$, zmienne $X_i$ są między sobą skorelowane na losowych poziomie

-   **Eksperyment C**: ustalone $p_s=20$, $p=50$ i $n=200$, manipulujemy poziomem korelacji $\rho \in  [0,1)$ zmiennych $X_i$

-   **Metryki oceny**: $\mathrm{MSE}$, obciążenie predykcji - $\mathrm{Bias}$, współczynnik determinacji $\mathrm{R}^2$, $\mathrm{TPR}$ i $\mathrm{FPR}$ - ocena selekcji zmiennych

## Analiza danych rzeczywistych (M=1000, losowe podziały 70/30)

Poddaliśmy analizie dwa zbiory, zawierające dane o różnych charakterze:

-   **zbiór *eyedata*** (pakiet *flare*): wysokowymiarowy zbiór ekspresji genów ($n=120$, $p=200$, $p>n$)
-   **zbiór *Hitters*** (pakiet *ISLR*): zbiór wynagrodzeń zawodników MLB ($n=322$, $p=19$, $n>p$) z silną współliniowością statystyk kariery
-   **Metryki oceny**: $\mathrm{MSE}$, obciążenie predykcji - $\mathrm{Bias}$, współczynnik determinacji $\mathrm{R}^2$ zwizualizowane na wykresach pudełkowych oraz umieszczone w tabelach w formacie "*średnia (mediana)".*

## Uruchomienie

Po opis wykorzystanego oprogramowania, wymaganego do ponownego przeprowadzenia symulacji i analiz odsyłam do pliku *requirements.txt*.

### Uruchomienie eksperymentów symulacyjnych

W celu ponownego przeprowadzenia wszystkich eksperymentów symulacyjnych należy uruchomić skrypt *eksperymenty.R*, który przeprowadzi obliczenia dla każdego z eksperymentów i umieści wyniki w następujących plikach w folderze *simulation_results*:

-   dla eksperymentu A - plik *eksperyment_A_wyniki.rds*

-   dla eksperymentu B - plik *eksperyment_B_wyniki.rds*

-   dla eksperymentu A - plik *eksperyment_C_wyniki.rds*

Jeśli nie chcemy uruchamiać wszystkich eksperymentów, a jedynie jeden z nich, to istnieje taka możliwość. Należy uruchomić skrypt uruchamiający wybrany eksperyment, o nazwie odpowiadającej oznaczeniu eksperymentu. Są to pliki *eksperyment_A.R*, *eksperyment_B.R*, *eksperyment_C.R*.

Następnie należy uruchomić skrypt *wizualizacje_eksperymenty.R*, aby wygenerować wykresy dla aktualnie uzyskanych wyników. Skrypt generuje/aktualizuje wykresy dla wszystkich eksperymentów od razu.

Gotowe wykresy znajdziesz w folderze *figures,* w plikach o rozszerzeniu *.png*, o nazwie postaci: *[nazwa_eksperymentu]\_wykres1\_[nazwa_metryki].png* (np. plik z wykresem metryki MSE dla eksperymentu A nosi nazwę: *eksperyment_A_wykres1_MSE.png*).

### Uruchomienie analizy danych rzeczywistych

Przygotowane do analizy zbiory danych znajdują się w folderze *data*, w plikach *eyedata.csv* i *Hitters.csv*. Nie musisz wczytywać ich z bibliotek ich pochodzenia.

W celu ponownego przeprowadzenia analizy danych rzeczywistych należy uruchomić skrypt *analiza_dane_rzeczywiste.R*, który przeprowadzi obliczenia dla obu zbiorów danych i umieści wyniki w następujących plikach w folderze *simulation_results*:

-   dla zbioru *eyedata* - plik *wyniki_eyedata.rds*

-   dla zbioru *Hitters* - plik *wyniki_hitters.rds*

Jeśli chcesz ponowić analizę jedynie dla jednego ze zbiorów, to należy uruchomić skrypt zawierający w nazwie, tytuł zbioru danych, którym jesteśmy zainteresowani. Są to pliki *analiza_eyedata.R*, *analiza_hitters.R*.

Następnie w celu uzyskania aktualnych wykresów i tabel należy uruchomić (zbiorczy dla obu zbiorów) skrypt *wizualizacje_dane_rzeczywiste.R*.

Gotowe wykresy znajdziesz w folderze *figures,* w plikach o rozszerzeniu *.png*, o nazwie postaci: *[nazwa_zbioru]\_boxplot\_[nazwa_metryki].png* (np. plik z wykresem metryki $\mathrm{R}^2$ dla zbioru *eyedata* nosi nazwę: *eyedata_boxplot_R2.png*).

Tabele znajdziesz w oddzielnym folderze *tables*, w odpowiednim dla zbioru pliku: *tabela_eyedata.rds* lub *tabela_hitters.rds*.

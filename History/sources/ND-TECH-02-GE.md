<!-- Source: ND-TECH-02-GE.pdf, Norsk Data (Herausgeber), "Integrierte Datenverarbeitung fuer Konstruktion und Arbeitsplanung - Eine Einfuehrung in CAD/CAM" (German), scanned by Jonny Oddene for Sintran Data 2024. OCR to Markdown 2026-12-06 (OCR text, not checked against the scan). -->

## Page 1

# INTEGRIERTE DATENVERARBEITUNG FÜR KONSTRUKTION UND ARBEITSPLANUNG

_Eine Einführung in CAD/CAM_

[Illustration of a human head silhouette containing mechanical gears]

[Photo: Gear illustration in human head silhouette]

_Scanned by Jonny Oddene for Sintran Data © 2024_

---

## Page 2

I'm sorry, the page is blank except for a note indicating it was scanned. Let me know if you need assistance with anything else.

---

## Page 3

# Norsk Data (Herausgeber)

**Integrierte Datenverarbeitung für Konstruktion und Arbeitsplanung**  
— Eine Einführung in CAD/CAM —

[Scanned by Jonny Oddene for Sintran Data © 2024]

---

## Page 4

I'm sorry, it looks like the scanned page is blank or doesn't contain any text or diagrams I can convert to Markdown. Let me know if there's anything else I can help with!

---

## Page 5

# Integrierte Datenverarbeitung für Konstruktion und Arbeitsplanung

– Eine Einführung in CAD/CAM –

herausgegeben von:

```
   ._      _     
  | |  ._|_ _|_  
  | |_|||_  | |  
  | | | | | |    
```

Norsk Data

[Scanned by Jonny Oddene for Sintran Data © 2024]

---

## Page 6

The image is blank except for a footer stating it was scanned by Jonny Oddene for Sintran Data © 2024.

---

## Page 7

# Vorwort

Der CAD/CAM-Markt wächst zur Zeit besonders schnell. Der Entwicklungsstand der Systeme läßt ihre Anwendung für eine Vielzahl von Konstruktions- und Arbeitsplanungsaufgaben zu. Programme und Hardware sind so leistungsfähig und kostengünstig geworden, daß eine wirtschaftliche Nutzung möglich ist.

Der Konkurrenzdruck und die Forderungen nach beschleunigter und verbesserter Produktgestaltung und Fertigung machen eine intensive Beschäftigung mit diesen neuen Möglichkeiten erforderlich. Sowohl Praktikern wie Studierenden soll deshalb mit dieser „Einführung in CAD/CAM” eine Hilfestellung bei der Einarbeitung in das Wissensgebiet gegeben werden.

Schwerpunktmäßig haben wir uns in diesem Buch auf Anwendungen von CAD/CAM-Systemen für den Maschinenbau beschränkt. Es werden zwei- und dreidimensionale Aufgabenstellungen sowie ihre Einbindung in den betrieblichen Informationsfluß behandelt. Eine Gesamtdarstellung des Gebietes, die beispielsweise auch Personal-Computer beinhaltet hätte, wäre über den Rahmen dieser Einführung hinausgegangen.

NORSK DATA ist Herausgeber dieses Buches. Es verfolgt das Ziel, eine möglichst allgemeine Beschreibung des Standes der Technik zu geben. Lediglich ein Großteil der praktischen Beispiele basiert auf unseren Produkten und ihren Anwendungen.

Unsere CAD/CAM-Produktreihe ist ein gutes Beispiel für die erfolgreiche Zusammenarbeit zwischen forschungsorientierten Instituten und produktion­orientierter Entwicklung in der Industrie. Wesentliche Vorarbeiten für unsere Produkte sind im Rahmen des APS-Projekts (Advanced Production System) in deutsch-norwegischer Zusammenarbeit entstanden. An den Arbeiten zum geometrischen Modellieren waren das Fraunhofer-Institut für Produktionsanlagen und Konstruktionstechnik in Berlin (IPK), das Institut für Werkzeugmaschinen und Fertigungstechnik der TU Berlin (IWF) sowie das SI (Zentralinstitut für Industrieforschung) in Oslo beteiligt. Die Kooperation hat zur Bereitstellung moderner CAD/CAM-Grundsysteme geführt. Wir haben uns dafür bei den Kooperationspartnern, aber auch beim BMFT (Bundesministerium für Forschung und Technologie) sowie beim norwegischen Industrieministerium und den Projektträgern KfK (Kernforschungszentrum Karlsruhe) sowie NTNF (Norges Teknisk Naturvitenskapelige Forskningsråd) zu bedanken.

---

## Page 8

# Vorwort

Den Herren Prof. Dr.-Ing. Dr.h.c. Günter Spur und Prof. Dr.-Ing. Frank-Lothar Krause vom IPK/IWF danke ich für ihre fachliche Unterstützung bei der Erstellung des Manuskripts.

Ich bedanke mich auch bei allen an der Herstellung des Buches beteiligten Mitarbeitern des Hauses NORSK DATA. Dem Carl-Hanser-Verlag sei für die rasche und sorgfältige Umsetzung unserer Idee zu diesem Buch gedankt.

Rolf Skår  
Geschäftsführer  
Norsk Data A.S  

Oslo, Mai 1986

## Anerkennung

Nur ein großes Engagement vieler Personen, die die umfangreiche Arbeit neben ihren eigentlichen Aufgaben erledigt haben, hat dieses Buch entstehen lassen. Ich bin besonders den Herren Prof. Dr.Ing. Dr. h.c. Günter Spur und Prof. Dr.-Ing. Frank-Lothar Krause dankbar, die durch ihre fachliche Unterstützung das Buch entscheidend mitgestaltet haben. Aber vielen anderen Personen bin ich ebenfalls für ihre Mitarbeit zu Dank verpflichtet.

Von Horst Enzelmüller stammt die Idee zu diesem Buch. Rainer Baltersee hat mich sehr bei der Redaktion unterstützt. Alle Mitarbeiter der TECHNOVISION Entwicklung haben Fragen, Bemerkungen, Ideen und Illustrationen beigetragen. Insbesondere hat Dietmar Rudolph die Zusammenstellung des Manuskripts und die Organisation der Produktion geleistet. Für Anmerkungen und Korrekturen danke ich Walter Seemann, den Mitarbeitern des CAD/CAM-Marketings und der Werbeagentur Frey.

Sämtliche Phasen der Entstehung dieses Buchs wurden mit Hilfe von Norsk Data Computern durchgeführt. Silke Winkler und Gabriele Schmitz erstellten mit dem Norsk Data Textverarbeitungssystem NOTIS das Manuskript, Åse Berntsen und Torill Rumma lieferten daraus mit Hilfe des Norsk Data Satzsystems NORTEXT die Druckvorlage. Auch dafür sei ihnen herzlich gedankt. Ein Großteil der Abbildungen entstand mit Hilfe des CAD/CAM-Systems ND-TECHNOVISION. Die Farbfotos steuerte Olaf Bergmann bei. Last but not least gilt mein Dank Herrn Klaus Webereck und dem Carl-Hanser-Verlag.

David G.U. Primrose  
Leiter der Entwicklung TECHNOVISION  
Norsk Data GmbH  

Mülheim a.d. Ruhr, Mai 1986  

---

VI

---

## Page 9

# Inhaltsverzeichnis

1 Einleitung  
&nbsp;&nbsp;&nbsp;&nbsp;1

2 Aufbau von CAD/CAM-Systemen  
&nbsp;&nbsp;&nbsp;&nbsp;5  
2.1 Rechnerunterstützte Konstruktion und Arbeitsplanung  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;5  
2.2 Aufbau von CAD/CAM-Rechnersystemen  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;8  
2.3 Aufbau von CAD/CAM-Softwaresystemen  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;14  
2.4 CAD/CAM-Arbeitsplätze  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;24

3 Zeichnungserstellung und geometrisches Modellieren  
&nbsp;&nbsp;&nbsp;&nbsp;31  
3.1 Methoden  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;31  
3.2 Aufbau und Wirkungsweise eines Grundsystems  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;39  
3.2.1 Grundfunktionen zur Herstellung technischer Zeichnungen  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;39  
3.2.2 Dreidimensionale Geometrieverarbeitung  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;57

4 Anwendungssysteme  
&nbsp;&nbsp;&nbsp;&nbsp;75  
4.1 Konstruktionsorientierte Anwendungen  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;75  
4.1.1 Allgemeines  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;75  
4.1.2 Normteile  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;75  
4.1.3 Blechteile  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;77  
4.1.4 Entscheidungstabellen  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;80  
4.1.5 Finite-Elemente-Berechnungen  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;82  
4.1.6 Schaltplanerstellung  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;83  
4.1.7 Verbindung von Grafik und Text  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;85  
4.2 Technologische Planung  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;87  
4.2.1 Bedeutung der Geometrie  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;87  
4.2.2 Rechnerunterstützte Arbeitsplanung  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;87  
4.2.3 NC-Programmierung  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;96  
4.2.4 Roboterprogrammierung  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;102

5 Integrierte technische Datenverarbeitung  
&nbsp;&nbsp;&nbsp;&nbsp;105  
5.1 Deutung der Integration  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;105  
5.2 Datenbanken als Integrationsmittel  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;108  
5.3 Datenschnittstellen  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;112  
5.4 Integration von CAD/CAM mit PPS  
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;115

VII

---

## Page 10

# Inhaltsverzeichnis

| Kapitel | Titel                                                    | Seite |
|---------|----------------------------------------------------------|-------|
| 6       | Auswahl und Einführung von CAD/CAM-Systemen              | 117   |
| 7       | Entwicklungstendenzen der CAD/CAM-Technologie            | 127   |
| 8       | Schrifttum                                               | 143   |
| 9       | Anhang: Norsk Data Dokumentation                         | 149   |

VIII

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 11

# Einleitung

Die Rechnerunterstützung für Konstruktion und Arbeitsplanung wurde durch Arbeiten des MIT (Massachusetts Institute of Technology) an der Programmiersprache APT (Automatically Programmed Tools) für numerisch gesteuerte Werkzeugmaschinen begonnen. In der Zeit zwischen 1957 und 1959 wurde dort in Zusammenarbeit von Maschinenbauern, Elektrotechnikern und Mathematikern auch die Frage diskutiert, ob es eine über die NC-Programmierung hinausgehende Möglichkeit der Rechnernutzung in dem der Arbeitsplanung vorgelagerten Bereich geben könnte. Die Fragestellung war, ob die mit APT mögliche Programmierung von Werkzeugwegen ergänzt werden könnte durch die Beschreibung des Werkstückes und ob dann nicht eine automatische oder automatisierte Übergabe der Werkstückgeometrie an die NC-Programmierung zu realisieren ist. Mit dieser Fragestellung ist der Schritt zum Begriff CAD (Computer Aided Design) gemacht worden, der heute für sich allein oder als CAD/CAM den Anwendungsbereich rechnerunterstützter Geometrieverarbeitung in der Konstruktion und Arbeitsplanung bezeichnet. CAM (Computer Aided Manufacturing) steht für rechnerunterstützte Fertigung. Die Rechnerunterstützung in Konstruktion und Arbeitsplanung mit einem Begriff zu belegen ist sinnvoll, weil die Konstruktion im Maschinenbau als eine Geometrieverarbeitung unter funktionalen und physikalischen Voraussetzungen angesehen werden kann und die Arbeitsplanung als eine Geometrieverarbeitung unter technologischen Randbedingungen. Der Begriff Arbeitsplanung wird für die Aufgaben technologischer Planung für konventionelle und numerisch gesteuerte Werkzeugmaschinen verwendet.

Unter CAD- beziehungsweise CAD/CAM-Technologie werden die Kenntnisse, die sich auf Methoden, Verfahren und Anwendung der rechnerunterstützten Konstruktion und Arbeitsplanung beziehen, verstanden. CAD/CAM-Technologie ist damit die Lehre der im Konstruktions- und Arbeitsplanungsprozeß anwendbaren Verfahren der rechnerunterstützten Informationsverarbeitung.

CAD- beziehungsweise CAD/CAM-Technik ist das gesamte Fachgebiet der rechnerunterstützten Konstruktion und Arbeitsplanung[1].

Neben den im übergreifenden Sinn verwendbaren Begriffen sind auch andere Termini in Gebrauch, Bild 1-1. CAP (Computer Aided Planning) wird für den Aufgabenbereich der rechnerunterstützten Arbeitsplanung, CAQ (Computer Aided Qualitycontrol) für die Aufgaben der rechnerunterstützten Qualitätssicherung verwendet. Mittels PPS-Systemen (Produktionsplanung und -steuerung) werden die Informations- und Materialflüsse in einem Betrieb gelenkt. Dabei wird auch der Dispositionsaspekt berücksichtigt.

```
   +--------------------------------+
   |                                |
   |        Bild 1-1: Beispiel      |
   |                                |
   +--------------------------------+
```

---

## Page 12

# Einleitung

```mermaid
flowchart TD
    Auftrag --> |CAD/CAM| Konstruktion
    Konstruktion --> |CAP| Arbeisplanung
    Arbeisplanung --> |CAM-PPS| Fertigung
    Fertigung --> Produkt
    Konstruktion --> admin[administrative Datenverarbeitung]
    admin --> Konstruktion
    Arbeisplanung --> admin
    admin --> Arbeisplanung
    Fertigung --> admin
    admin --> Fertigung
    Konstruktion --> qa[rechnerunterstützte Qualitätssicherung]
    qa --> Konstruktion
    Arbeisplanung --> qa
    qa --> Arbeisplanung
    Fertigung --> qa
    qa --> Fertigung
    
    subgraph CIM
    Konstruktion
    Arbeisplanung
    Fertigung
    end
```

_Bild 1-1: Begrifferläuterung_

---

## Page 13

# Einleitung

CAE (Computer Aided Engineering) ist die Nutzung von Computern für Ingenieuraufgaben und damit sehr umfassend, aber vielleicht auch etwas unscharf interpretiert. CIM ist die Abkürzung für Computer Integrated Manufacturing, das ist die rechnerintegrierte Fabrik [2].

Die Begriffe sind Wandlungen unterworfen, so daß eine vollständige Festschreibung beim Stand der Technik nicht angebracht erscheint.

Die Wirtschaftlichkeit von CAD/CAM-Systemen ist durch eine erhöhte Bearbeitungsgeschwindigkeit, verbesserte Qualität und die Möglichkeit der Weitergabe von Daten an nachfolgende Bearbeitungsaufgaben zu sehen. Der Integrationsaspekt wird unter der Zielsetzung der rechnerintegrierten Fabrik immer wichtiger. Die Integration wird durch eine gemeinsame Nutzung von Daten angestrebt, die Programmsystemen auf unterschiedlichen Rechnern und Maschinensteuerungen über Rechnernetzwerke verfügbar gemacht werden sollen. _Bild 1-2_ enthält eine Konzeption für die integrierte Datenverarbeitung in der Fabrik durch Nutzung einer gemeinsamen Datenbasis. Aufgrund der Bedeutung geometrieorientierter Daten für den Bereich der technischen Datenverarbeitung kann die CAD/CAM-Technologie als eine Ausgangsbasis für CIM angesehen werden. Damit wird nicht nur die Kommunikation im eigenen Betrieb auf eine neue Grundlage gestellt. Der Datenaustausch mit Kunden und Zulieferern ist eine weitere Möglichkeit zur Beschleunigung und Verbesserung der Kommunikation, Konstruktion und Fertigung.

Neben den technischen Voraussetzungen müssen von den Unternehmen auch organisatorische Rahmenbedingungen für eine erfolgreiche Anwendung der CAD/CAM-Technologie geschaffen werden. Je größer die Bereiche der rechnerunterstützten Aufgaben durch stufenweise Einführung werden, desto vielfältiger sind die Anforderungen an Kommunikation und Integration. Die konventionellen Organisationsstrukturen müssen daher überdacht und den neuen Technologien angepaßt werden.

---

## Page 14

# Einleitung

```mermaid
flowchart TB
    Kunde -->|Anfrage| Vertrieb
    Kunde -->|Lieferung| Auftragsbearbeitung[Auftrags-\nbearbeitung]
    Vertrieb -->|Angebots-\nbearbeitung| Angebotsbearbeitung[Angebots-\nbearbeitung]
    Vertrieb -->|Angebot| Angebots-/Auftragsbearbeitung
    Angebotsbearbeitung --> Auftragsbearbeitung
    Auftragsbearbeitung -->|Auftrag| Auftragsbearbeitung
    Auftragsbearbeitung -->|Auftrag| Auftragseingabe[Auftrags-\neingabe]
  
    CADCAM[(CAD/CAM)] --> Konstruktion
    Konstruktion --> Arbeitsplanung[Arbeits-\nplanung\nNC-Programmierung]
    Auftragseingabe --> GemeinsamDatenbasis
    GemeinsamDatenbasis((Gemeinsame\nDatenbasis)) 
    GemeinsamDatenbasis --> Konstruktion
    GemeinsamDatenbasis --> Arbeitsplanung
    GemeinsamDatenbasis --> Einkauf
    GemeinsamDatenbasis --> Fertigung
    GemeinsamDatenbasis --> FertigungMontage[Fertigung-\nMontage]
    GemeinsamDatenbasis --> Auftragsbearbeitung[Auftrags-\nbearbeitung]
    GemeinsamDatenbasis --> Rechnungswesen
    GemeinsamDatenbasis --> Qualitätswesen[Qualitäts-\nwesen]
    
    Einkauf --> Materialienwesen[Material-\nwesen]
    Qualitätswesen --> Qualitätsprüfung
    GemeinsameDatenbank[(Zugriffe auf gemeinsame Datenbank\n-Informations-\n-Materialfluss-)]
```

Bild 1-2: Konzeption einer integrierten Datenverarbeitung in der Fabrik.

---

## Page 15

## 2 Aufbau von CAD/CAM-Systemen

### 2.1 Rechnerunterstützte Konstruktion und Arbeitsplanung

Die rechnerunterstützte Konstruktion und Arbeitsplanung wird mit CAD/CAM-Systemen durchgeführt, die aus Arbeitsperson, Hardware, Betriebssoftware und CAD/CAM-Software bestehen. Häufig wird der Begriff CAD/CAM-System auch nur für das CAD/CAM-Softwaresystem verwendet, Bild 2.1-1.

```mermaid
flowchart TD
    A[graphische Ein- und Ausgabe] --> B[Interpreter]
    B --> C[Systemsteuerung]

    subgraph 
        D[ ]
        direction TB
        E[Berechnen Auslegen Nachrechnen] --> F[2D-Geometrie-verarbeitung]
        F --> G[3D-Geometrie-verarbeitung]
        G --> H[Zeichnungs-erstellung]
        H --> I[Arbeitsplanung NC-Programmierung Stücklisten Qualitäts-sicherung]
    end

    C --> E
    B --> N[rechnerinterne Darstellung]
    N --> O[Ergebnisdarstellung]

    P[Informieren] --> Q[Daten-archiv]
    
    subgraph Basissystem
        R[Veränderungen]
    end

    subgraph Erweiterungen
        direction LR
        S1[ ]
        S1 --> T[Stück-liste]
        T --> U[Arbeits-plan]
        U --> V[NC-Daten]
    end
```

*Bild 2.1-1: Aufbau eines CAD/CAM-Systems*

---

## Page 16

# Aufbau von CAD/CAM-Systemen

Die zentrale Komponente der CAD/CAM-Software ist die rechnerinterne Objekt­darstellung [3]. Mit ihrer Hilfe können die Objek­tgeometrie, -topologie und -technologie sowie organisatorische Daten ge­speichert werden. Durch einen graphischen Dialog kann die Arbeitsperson die Initialisierung und Steuerung des CAD/CAM-Prozesses durchführen.

Datenbanken ermöglichen die Langzeitspeicherung von erarbeiteten Konstruktions- und Arbeitsplanungsergebnissen. CAD/CAM-Systeme sollen so ausgelegt sein, daß eine Erhöhung der Wirtschaftlichkeit durch kürzere Durchlaufzeiten und verbesserte Qualität erreicht wird. Dieses Ziel ist jedoch nur realisierbar, wenn die Anforderungen und Möglichkeiten aufeinander abgestimmt sind, Bild 2.1-2. Die CAD/CAM-Technologie kann beim Stand der Technik al­gorithmierbare Prozesse automatisieren und damit Routinetätigkeiten einschränken. Dadurch entstehen für Konstrukteure und Arbeitsplaner mehr Freiraum zum kreativen Arbeiten und eine größere Ergebnissicherheit. Die Möglichkeit, in kurzer Zeit alternative Lösungen zu erarbeiten und rechnerisch zu überprüfen, führt zu einem höheren Qualitätsstandard. Eine Integration von Berech­nungs-, Zeichnungserstellungs- und Arbeitsplanungsaufgaben ist eine wesentliche Maßnahme zur Erreichung der Wirtschaftlichkeit bei der Anwendung von CAD/ CAM-Systemen. Voraussetzung dafür ist die Anpassung der Ablauf- und Auf­bauorganisation an die neue Technologie, weil nur auf diese Weise langfristige Erfolge erzielt werden können. An­alog zu NC-Technologie rechnet man mit einem Einführungsaufwand von ein bis zwei Jahren. Während des Einführungs­zeitraums wird zunächst überwiegend mit dem Grundsystem gearbeitet. Stufenweise kann dann die Wirtschaftlichkeit durch Anwendung von Makro- und Vari­antentechnik, durch die Entwicklung von Anwendungsmoduln und durch Inte­grationsmaßnahmen erhöht werden.

Es wird in schlüsselfertige und rechnerflexible CAD/CAM-Systeme unterschieden. Schlüsselfertige Systeme stellen eine Lieferein­heit von Hardware und Software dar. Bei rechnerflexiblen Systemen werden Hardware und Software getrennt bezogen. Bei schlüsselfertigen Systemen kann eine bessere Abstimmung zwischen den Hard- und Softwarekomponenten berücksichtigt werden, während rechnerflexible Systeme eine größere Unabhängigkeit von einzelnen Hardwareherstellern bieten.

---

[Page 6]

---

## Page 17

# Aufbau von CAD/CAM-Systemen

```mermaid
flowchart TB
    A[Hilfsmittel] --> B(Arbeiten mit CAD/CAM-Systemen)
    C[Leistungsstand] --> B
    D[Verbesserungen] --> B
    B --> E[Umstellungen]
    B --> F[Hemmnisse]
    
    subgraph A
        Bildschirm-arbeitsplatz
        Rechner
        automatische Zeichenmaschine
        Programme
        Datenbanken
    end
    
    subgraph C
        Zeichnen
        3D-Geometrie
        Berechnen
        Arbeitsplanung
        NC-Programmierung
        Stücklisten-verarbeitung
    end
    
    subgraph D
        einmalige Dateneingabe
        Qualität
        Geschwindigkeit
        Optimierung
        Integration
    end
    
    subgraph E
        Arbeitsplatz
        Arbeitstechnik und Denkweise
        Informationsfluss
        Organisation
        Ausbildung
    end
    
    subgraph F
        Kosten
        Systemergonomie
        Eingabeaufwand
        Informations-bereitstellung
        Konstruktions- und Arbeitsplanungslogiken
    end
```

*Bild 2.1-2: Einflüsse auf das Arbeiten mit CAD/CAM-Systemen[4]*

---

## Page 18

## 2.2 Aufbau von CAD/CAM-Rechnersystemen

Rechnersysteme, die zur Bearbeitung von CAD/CAM-Aufgaben verwendet werden, sind Universalrechner, die für eine Vielzahl von unterschiedlichen Aufgaben einsetzbar sind. Sie verfügen im Gegensatz zu Rechnern für administrative Aufgaben über grafische Peripheriegeräte, die sich für die Nutzung von CAD/CAM-Software eignen.

Rechnersysteme werden in verschiedenen Leistungs- und Preisklassen angeboten, vom Schreibtischcomputer (Personalcomputer) bis hin zum Großrechner. Normalerweise wird der Rechnerpreis durch die Leistungsfähigkeit bestimmt. Hierbei bedeutet Leistungsfähigkeit die Verarbeitungsgeschwindigkeit, die Größe der unterschiedlichen Speicher, die Eigenschaften der Peripherie und die Verfügbarkeit von Basisfunktionen. Die Beurteilung der Leistungsfähigkeit eines Rechnersystems ist eine komplexe Aufgabe, die mittels eines Leistungstests, auch Benchmark genannt, durchgeführt wird.

Ein großer Teil von CAD/CAM-Systemen wird auf Minicomputern angeboten. Diese Systeme haben eine Wortlänge von 32 Bit und erlauben so die Adressierung von genügend großen Speicherbereichen. Die Verarbeitungsgeschwindigkeit dieser Rechnerklasse ist in den letzten Jahren ständig gesteigert worden. Rechner dieser Art verfügen fast ausnahmslos über leistungsfähige Basissoftware und eine gute Unterstützung von Dialoganwendungen. Großrechner werden im Verbund mit CAD/CAM-Systemen häufig zur Verwaltung zentraler Datenbasen und zur Bearbeitung besonders rechenintensiver Aufgaben, wie beispielsweise komplexen Festigkeitsberechnungen, verwendet.

Eine größere Zahl von CAD/CAM-Modulen werden auf kleineren Rechnersystemen wie grafischen Arbeitsstationen, aber auch Personalcomputern angeboten, die selbständig oder im Verbund untereinander und mit größeren Rechnern arbeiten. Für ein klar definiertes, im allgemeinen aber beschränktes Aufgabenspektrum stellen sie eine preisgünstige Lösung dar.

Der Aufbau von Universalrechnern kann mit unterschiedlichem Detaillierungsgrad beschrieben werden. Die Zentraleinheit (Central Processing Unit, CPU) besteht aus den Komponenten Leitwerk, Rechenwerk, Speicherwerk und Ein-/Ausgabewerk. Wegen der zunehmenden Bedeutung von Rechnerkopplungen sollte die dafür erforderliche Funktionseinheit unabhängig vom Ein-/Ausgabewerk betrachtet werden. Auf diesem Grundkonzept basieren viele Rechnerarchitekturen. Beispielhaft wird in Bild 2.2-1 die Architektur eines leistungsfähigen 32-Bit-Minicomputers gezeigt. Als eine Besonderheit ist erkennbar, daß für die Steuerung der Ein- und Ausgabe und der erforderlichen Betriebssystemfunktionen ein eigener Prozessor verwendet wird, während die Bearbeitung der  

[Photo: Architecture diagram of a 32-bit minicomputer]

---

## Page 19

# Aufbau von CAD/CAM-Systemen

Die eigentlichen Aufgaben mit dem Zentralprozessor erfolgt. Beide Prozessoren sind über einen gemeinsamen Arbeitsspeicher verbunden.

```mermaid
flowchart TD
    A[MULTIPORT - SPEICHER]
    A --> B[MFM V - Bus]
    B --> C[ND 500]
    B --> D[GLOBALER SPEICHER]
    C --> E[DATEN-PORT]
    D --> F[BETRIEBS-PORT]
    B --> G[ND 100]
    G --> H[PORT 1]

    subgraph ND 100
        I[MPM - TREIBER]
        I --> J[ND 100 - Bus]
        J --> K[PRIVATER SPEICHER]
        J --> L[ND 100 CPU MPS CACHE]
    end

    subgraph ND 500
        M[A/A STUERUNG]
        M --> N[STUERUNG]
        N --> O[L/T]
    end

    H --> P[BET. MPS CACHE]
    P --> Q[DATEN]
    P --> R[CONTROLE - LOGIK]
```

_Bild 2.2-1: Hardwarearchitektur des Rechners NORSK DATA ND-500_

Die Steuerung von Massenspeichern und die schnelle Rechnerkopplung erfolgt über jeweils eigene Prozessoren, die den Gesamtdurchsatz von Daten erhöhen. Eine typische Rechnerkonfiguration eines CAD/CAM-Systems einschließlich der speziellen Peripherie zeigt _Bild 2.2-2_. Zur Beschleunigung der arithmetischen Operationen, denen besonders auch bei CAD/CAM-Anwendungen eine große Bedeutung zukommt, dient ein spezieller Floating-Point-Prozessor. Bei umfangreichen Anforderungen an Matrix-Berechnungen kann ein zusätzlicher Array-Prozessor eine wesentliche Leistungssteigerung bringen.

---

## Page 20

# Aufbau von CAD/CAM-Systemen

```mermaid
flowchart TD
    Rechner -->|Magnetband| ExterneRechner1
    Rechner -->|Kommandozeile| ExterneRechner2
    Rechner -->|Schnittstelle| PeripherieA
    Rechner -->|Zentraleinheit| Zentralprozessor
    Terminal -->|Kabel| GrafischerArbeitsplatz
    GrafischerArbeitsplatz -->|Kabel| HardcopyPer
    Zeichentablet -->|Schnittstelle| GrafischerArbeitsplatz
    Drucker -->|Kabel| GrafischerArbeitsplatz

    subgraph Rechner
        AritmetikProzessor
        Zentralprozessor
        E/A-Prozessor
    end
    subgraph Peripherie
        PeripherieA & PeripherieB
    end
```

Bild 2.2-2a: **NORSK DATA ND-500, Hardwarekonfiguration für CAD/CAM-Anwendungen**

Unter Basissoftware versteht man Programme, die üblicherweise vom Rechnerlieferanten mitgeliefert werden und erst eine Nutzung des Rechnersystems ermöglichen. Benutzerspezifische Programme umfaßt die Basissoftware nicht, obwohl die Grenzen fließend sind. Zur Basissoftware zählt man

- das Betriebssystem
  - mit der eigentlichen Hardware-Steuerung,
  - speziellen Dienstprogrammen,
  - dem Datei-Verwaltungssystem (File System),
  - der Datenkommunikations-Steuerung und
  - der Peripherie-Steuerung;

---

## Page 21

# Aufbau von CAD/CAM-Systemen

- die Sprachsysteme (Compiler) wie FORTRAN, COBOL, PASCAL
  - bestehend aus dem Programmerstellungsteil einschließlich einem Programm-Editor und anderen Hilfsprogrammen und
  - dem zur Ausführung benötigten Laufzeitsystem;

- die Datenbanksysteme mit Teilen für
  - Datenbank-Strukturierung,
  - Datenspeicherung,
  - Datenabfrage,
  - Datensicherung und
  - Erzeugung von Listen;

- die Rechner-Rechner-Kopplung für
  - Rechner des gleichen Herstellers,
  - Rechner anderer Hersteller,
  - lokal vorhandene Rechner oder
  - entfernt stehende Rechner und
  - Verfügbarkeit von Standard-Schnittstellen;

- die Werkzeuge zur Erstellung von Anwendungssoftware wie
  - Masken-Generatoren,
  - Programm-Generatoren,
  - Grafik-Moduln.

Die Leistungsfähigkeit der Basissoftware bestimmt noch stärker als die Hardware die Gesamtleistung des Systems. Generell muß man bei der Leistungsbeurteilung zwei Einsatzfälle unterscheiden: Es wird ein geschlossenes CAD/CAM-System benutzt, bei dem die Leistungsfähigkeit der verwendeten Basissoftware-Moduln nur an der Leistungsfähigkeit des CAD/CAM-Systems erkennbar ist, oder es wird ein für Erweiterungen und zusätzliche Anwendungen offenes System benutzt. Im letzteren Fall werden Basissoftware-Moduln zur Software-Erstellung angewendet.

Die Funktionalität der Basissoftware ist maßgebend für die Integrationsfähigkeit von Anwendungssoftware und Rechnersystemen. Dadurch werden wesentliche Eigenschaften der rechnerintegrierten Fabrik (CIM) durch die Leistungsfähigkeit der Basissoftware bestimmt.

---

## Page 22

# Aufbau von CAD/CAM-Systemen

[Photo: ND 500-Computer with peripherals for CAD/CAM applications]

*Bild 2.2-2b: Abbildung eines ND 500-Rechners mit Peripherie für CAD/CAM-Anwendungen*

---

Scanned by Jonny Oddene for Sintran Data © 2024

12

---

## Page 23

# Aufbau von CAD/CAM-Systemen

```mermaid
graph TD
    A[CAD-Arbeitsplätze] --> B(Datenfernübertragung)
    A --> C(ND 560/CX)
    D[CAD-Arbeitsplätze] --> E(Datenfernübertragung)
    D --> F(ND 560/CX)
    B -- ND --> G(COSMOS Netzwerk)
    B -- IBM --> G
    G --> C
    G --> F
    C --> H(Plotter DIN A0)
    C --> I(Plotter DIN A3)
    F --> J(Drucker)
    F --> K(Drucker)
    K --> L(Drucker)
    L --> M(Personal Computer)
    M --> N[Arbeitsplätze für kommerzielle Anwendungen]
    N --> O[Arbeitsplätze für kommerzielle Anwendungen]
```

**Bild 2.2-3:** Hardwarekonfiguration für kommerzielle und CAD/CAM-Anwendungen, Beispiel Fa. Friedrich Deckel AG, München

Ein Beispiel für eine Systemkonfiguration, bei der eine über die reine CAD/CAM-Thematik hinausgehende Rechnternutzung ersichtlich ist, zeigt Bild 2.2-3.

Der verstärkte Einsatz von Rechnern als Werkzeug für CAD/CAM-Aufgaben verlangt auch eine dauernde Einsatzfähigkeit der Computer und einen hohen Schutz vor dem Verlust der relevanten Daten. Das letztere läßt sich teilweise durch die Organisation periodischer Datensicherung erreichen. Zumindest kann damit der Datenverlust klein gehalten werden. Die weitgehende Einsatzfähigkeit kann man durch entsprechende Wartungsverträge absichern.

Weitergehende Verbesserungen der Betriebssicherheit von Rechnersystemen werden in Form von Doppelrechnersystemen, die auf einer gemeinsamen Datenbank arbeiten können, angeboten. Fehlertolerante Systeme bieten die höchste Betriebssicherheit.

---

## Page 24

## 2.3 Aufbau von CAD/CAM-Softwaresystemen

CAD/CAM-Software ist Anwendersoftware, die sich der Basissoftware einer Rechenanlage bedient. Für die Abarbeitung eines Programmsystems benötigt der Anwender im Allgemeinen keine Kenntnisse des Programmaufbaus, der Datenhaltung und der Programmiersprache. Für die Beurteilung eines CAD/CAM-Systems sind jedoch eine Reihe von softwaretechnischen Fragen wichtig, weil die Leistungsfähigkeit, die Integrationsfähigkeit und die Erweiterungsmöglichkeiten davon abhängen.

Die beim Stand der Technik am häufigsten verwendete Programmiersprache für CAD/CAM ist FORTRAN. Die Einschränkungen dieser Programmiersprache hinsichtlich strukturierter Programmierung, dynamischer Datenfelder, rekursiver und paralleler Prozesse sind bisher hingenommen worden, um den Standardisierungseffekt zu nutzen. Zur Steigerung der Effizienz sind CAD/CAM-Programmsysteme sehr häufig mit einem kleineren Anteil von Assemblerprogrammen gekoppelt, die zur Ausnutzung der jeweiligen Betriebssystemvorteile für Plattenzugriffe und grafische Ein- und Ausgabe dienen. Programmiersprachen wie BASIC, PL/I, PASCAL, C und COBOL sind bisher nur vereinzelt für CAD/CAM-Systeme angewendet worden.

Die funktionale Beschreibung von CAD/CAM-Systemen ist zunächst unabhängig von der verwendeten Programmiersprache. Die Programmvorgabe kann verbal und mittels grafischer Dokumentationsmittel vorgenommen werden. Die Codierung der Programme erfordert einen sehr hohen Aufwand, weil es aufgrund der praktisch unendlich vielen Parameterwerte technisch nicht möglich ist, ein Programm nach Fertigstellung auf Fehlerfreiheit zu testen. Es muß bereits bei der Codierung mit höchster Sorgfalt gearbeitet werden. Die beim Codieren in das Programm aufgenommene Dokumentation ist für Erweiterungen und Veränderungen außerordentlich wichtig. In Ergänzung zur Systemdokumentation ist sie ein weiterer Aspekt zur Bewertung von CAD/CAM-Systemen. Das Systemhandbuch muß vor allem die Schnittstellenvereinbarungen beschreiben, mit deren Hilfe zusätzliche Daten und Programme entwickelt werden können. Das Benutzerhandbuch ist die für den Anwender des Systems am CAD/CAM-Arbeitsplatz bestimmte Dokumentation. Die Benutzerfreundlichkeit eines CAD/CAM-Systems wird auch durch diese Handbücher bewertbar.

Die Eigenschaften von CAD/CAM-Software können wie folgt beschrieben werden: Es muß von einer personell durchgeführten Programmierung ausgegangen werden. Die Möglichkeiten der automatisierten Erzeugung von Programmteilen aus Aufgabenbeschreibungssprachen stehen erst am Anfang ihrer Entwicklung. Zur Herstellung von Software werden zunehmend Hilfsmittel wie Spezifikationssysteme und Verifizierungssoftware angewendet. Die Struktur der Systemelemente zeigt sich hier besonders notwendig.

---

## Page 25

# Aufbau von CAD/CAM-Systemen

Universellen Systeme, die aus problemunabhängiger und aus problemabhängiger Software bestehen, können wie folgt gegliedert werden [7]:

- Basisssoftware wie File-Management-Programme, Compiler, Texteditoren,
- Datenbanken mit Speicher-, Such-, Lösch-, Änderungs- und Auswerteprogrammen,
- Grafiksoftware wie grafische Grundprogramme, grafische Editierprogramme,
- Grafische Programmiersprache zum Erstellen grafischer Programme und zum Manipulieren von Geometrieprogrammen,
- CAD/CAM-Geometriesoftware mit zwei- und dreidimensionaler Geometrieverarbeitung und zum Erzeugen rechnerinterner Darstellungen,
- CAD/CAM-Software für Aufgaben wie Berechnung und NC-Programmierung.

Der Kern von CAD/CAM-Systemen ist mit geometrischen Modellierern bereitzustellen. **Bild 2.3-1** gibt eine Übersicht über die Gestaltungsmöglichkeiten.

Die Abarbeitung von CAD/CAM-Software kann automatisch und interaktiv erfolgen. Infolge der hohen Benutzerfreundlichkeit des grafischen Dialogs werden Systeme mit hohen automatischen Anteilen, aber mit grafisch-interaktiven Entscheidungsmöglichkeiten für Konstrukteure und Arbeitsplaner bevorzugt. Die Anwendungsbereiche lassen sich in Berechnen, Zeichnen, Arbeitsplanung und NC-Programmierung einteilen. Die Software kann schlüsselfertig und rechnerflexibel realisiert werden. Hinsichtlich der Eingabe bestehen zwei Möglichkeiten: 

- Problemorientierte Programmiersprachen für Stapelverarbeitung 
- oder Dialogverarbeitung mit alphanumerischen und grafischen Elementen. 

Der grafische Dialog kann entweder mit Hilfe der statischen Menütechnik über Eingabetablett und Funktionstastatur oder mit Hilfe der dynamischen Menütechnik über auf dem Bildschirm dargestellte identifizierbare Kommandos erfolgen. Die einzugebenden Elemente lassen sich in Basiselemente, Symbole und Varianten unterteilen, **Bild 2.3-2**.

Die Eingabetechniken müssen neben den rein technischen auch denen der Ergonomie genügen. Die Benutzerfreundlichkeit von CAD/CAM-Systemen entscheidet zu einem großen Teil über die Akzeptanz der neuen Arbeitstechniken, **Bild 2.3-3**.

---

## Page 26

# Aufbau von CAD/CAM-Systemen

```mermaid
graph TD;
    A("geometrische Modellierer") 
    subgraph Verarbeitungstiefen
        A1["Varianten Generierung Kombination"]
    end
    subgraph Topologie
        A2["determiniert prozedural"]
    end
    subgraph Grundelemente 1
        A3["2D, 3D analytisch, analytisch nicht, diskriptiv, hybrid"]
    end
    subgraph Grundelemente 2
        A4["Prüfkörper gen. Rotationskörper gen. Schnittebenen gen. Schnitthaufen gen. Flächenverknüpfung, Körperverknüpfung"]
    end
    subgraph Visualisierungsfähigkeit
        A5["2D, 3D, Strichen, Zeichnungen, Animationen, 2D, 3D Spiegelungen, 2D, 3D Flächen-Ausleihungen, Farben, Texturen, affine Transformationen"]
    end
    subgraph Modelleinschränkungen
        A6["nur 2D, 20 mit 3D, 30 mit 2D, 20 beliebig, 30 topologiefrei, topologiegebunden"]
    end
    subgraph Eingabe
        A7["alphanumerisch, grafischer Dialog, Sprachbefehle, Handskizzen, Konstruktionsprog."]
    end
    subgraph Kommunikation
        A8["interne, externe, Kommunikation, Dateisysteme, graphischer Austausch, Kopplungsschiene, Datenbasis"]
    end
    subgraph Rechnerinterne Modelle
        A9["Symbole, Drähtmodelle, Flächenmodelle, Volumenmodelle, Hybride Modelle"]
    end
    
    A --> A1
    A --> A2
    A --> A3
    A --> A4
    A --> A5
    A --> A6
    A --> A7
    A --> A8
    A --> A9
```

*Bild 2.3-1: Gestaltungsmöglichkeiten geometrischer Modellierer [4]*

---

## Page 27

# Aufbau von CAD/CAM-Systemen

## EINGABE-SYSTEMATIK

|              | 2D                                      | 3D                                      |
|--------------|------------------------------------------|-----------------------------------------|
| Grundelemente | ![Grundelemente 2D](ascii-grund-2d)      | ![Grundelemente 3D](ascii-grund-3d)     |
| Symbole      | ![Symbole 2D](ascii-symbole-2d)          | ![Symbole 3D](ascii-symbole-3d)         |
| Varianten    | ![Varianten 2D](ascii-varianten-2d)      | ![Varianten 3D](ascii-varianten-3d)     |

```plaintext
ascii-grund-2d
--------------
+------------+
|            |
+------------+

   \      /
    ------
```

```plaintext
ascii-grund-3d
--------------
   _ 
 _|_|
/____ [Pipe]
|____|
```

```plaintext
ascii-symbole-2d
----------------
   --+
     |
     |
```

```plaintext
ascii-symbole-3d
----------------
   __
  |__|
    \
     \
  ------ 
```

```plaintext
ascii-varianten-2d
------------------
A
+----------------+
|                |
+----------------+
   B = f(A)
```

```plaintext
ascii-varianten-3d
------------------
       A
     __|__
    |____| B
   B = f(A)
```

*Bild 2.3-2: Systematik geometrischer Bauteilbeschreibungen*

![Bild 2.3-3: Einflüsse auf die Benutzerfreundlichkeit](ascii-einfluesse)

```plaintext
ascii-einfluesse
----------------
              SY S T E M               
       +--------------------+
      /       ANPASSUNG        \
     /      DER TECHNOLOGIE     \
+----------------+       +---------------+
|   TOLERANTES   |       |  ZUVERLÄSSIG- |
|     VERHALTEN  |       |   KEIT        |
+----------------+       +---------------+
 \    LERNEN       /  \   ANPASSUNG        /
  \  DER SPRACHE /    \  DER SYSTEME UND /
   +-------------+   +------------------+
         VERHALTEN    ERWARTBAR
         BEEINFLUSSBAR
```

*Bild 2.3-3: Einflüsse auf die Benutzerfreundlichkeit [5]*

---

## Page 28

# Aufbau von CAD/CAM-Systemen

Rechnerinterne Objektdarstellungen sind operationale Datenbasen für CAD/CAM-Systeme, **Bild 2.3-4**. Von der Auslegung der rechnerinternen Objektdarstellung hängt das Spektrum der Anwendungsmöglichkeiten ab. Einflüsse auf die Gestaltung rechnerinterner Darstellungen gehen von programmtechnischen Randbedingungen und der geplanten Anwendung aus. Rechnerinterne Darstellungen können in Form und Datenfeldern oder als Modelle realisiert sein. Modelle bestehen in diesem Zusammenhang aus Daten, Struktur und Algorithmen.

```mermaid
flowchart TD
    A(Kommunikation) --> B(rechnerinterne<br>Objektdarstellung)
    C(Aufgabenbearbeitungs-<br>methoden) --> B
    B --> D(Datenarchiv und<br>Programmbibliothek)
```

**Bild 2.3-4**: Verallgemeinerter CAD/CAM-Systemaufbau mit rechnerinterner Objektdarstellung\[6\]

**Bild 2.3-5** stellt den Abbildungsprozeß von einem realen oder gedachten Objekt in eine rechnerinterne Darstellung dar. Informationsmodelle müssen alle zu verarbeitenden Elemente und erforderlichen Beziehungen zwischen den Elementen beinhalten. Das Informationsmodell ist die Basis der Geometriealgorithmen, da die Funktionen der Geometrieverarbeitung mit den verfügbaren Elementen realisiert werden müssen. **Bild 2.3-6** enthält die verarbeitbaren Elemente eines 2D/3D-Geometrieverarbeitungssystems.

---

## Page 29

# Aufbau von CAD/CAM-Systemen

```mermaid
graph LR
    A(Reales oder gedachtes Objekt) --> B[Informationsmodell]
    B --> C[Speichermodell]
    C --> D[Speicherungsmodell]
    D --> E[Datenmodell]
```

## Informationsmodell

| Daten                       | Elemente und Strukturen | Modell-    |
| --------------------------- | ----------------------- | -------   |
| Volumen, Flächen, Punkte    | Konkurrelemente         |           |
|                             |                         | algo-rahmen |

Abstrakte oder reale funktionale Darstellung

## Speichermodell

| Daten                  | Elemente und Strukturen | Modell-     |
| ---------------------- | ----------------------- | ---------  |
| Arbeitsspeicher:       | Daten                   | Programm    |
| [ ][ ][ ][ ][ ]        | in einer                | in einer    |
|                        | Programmiersprache      | [illegible] |
|                        | als Ausdrücke oder      | Operationen |
|                        | Anweisungen oder        |            |
|                        | Operationen             |            |

Physikalische, rechnerinterne Darstellung

## Speicherungsmodell

| Daten                  | Elemente und Strukturen | Modell-     |
| ---------------------- | ----------------------- | ---------  |
| Felder, Zeigern        | Programm                 | Programm    |
| [ ][ ][ ][ ][ ]        | in einer                 | in einer    |
|                        | Programmiersprache       | [illegible] |
|                        | als Ausdrücke oder       | Operationen |
|                        | Anweisungen oder         |            |
|                        | Operationen              |            |

Abstrakte, programmierte Darstellung

## Datenmodell

| Daten                  | Elemente und Strukturen | Modell-     |
| ---------------------- | ----------------------- | ---------  |
| Blockdarstellung       | Liste                   | Operationen |
|                        | von algorithmischen     |           |
|                        | Rahmen                  |           |

Abstrakte, logische Darstellung

---

**Bild 2.3-5:** Umsetzungsvorgang von realen oder gedachten Objekten in rechnerinterne Darstellungen (b.1.4)

[Photo: Diagram of a mechanical part]

---

## Page 30

# Aufbau von CAD/CAM-Systemen

|               |                                                   |
|---------------|---------------------------------------------------|
| **BAUGRUPPEN** | ![Baugruppen](geometry1.png)                    |
| **EINZELTEILE** | ![Einzelteile](geometry2.png)                  |
| **FLÄCHEN**    | ![Flächen](geometry3.png)                       |
| **KONTURELEMENTE** | ![Konturelemente](geometry4.png)            |
| **PUNKTE**     | ![Punkte](geometry5.png)                        |

*Bild 2.3-6: Geometrische Elemente eines 2D/3D-Systems, Beispiel TECHNOVISION*

Die Verarbeitung der mittels Daten und Struktur abgespeicherten Elemente erfolgt über die Modell- und Anwenderalgorithmen. Dabei bilden die Modellalgorithmen ein spezielles Datenhandhabungssystem, das ein Zufügen, Lesen und Löschen von Elementen und ihren Relationen sowie der zugehörigen beschreibenden Daten ermöglicht. Die Schnittstelle der Modellalgorithmen sind Unterprogrammaufrufe. In Bild 2.3-7 ist das Zusammenwirken der Modellbestandteile und des Anwenderalgorithmus dargestellt. Der Anwenderalgorithmus kann gegliedert werden in die Modulin der geometrischen Modellierung und zusätzliche anwendungsorientierte Programme, die Daten der rechnerorientierten Objektdarstellung verarbeiten.

CAD/CAM-Software kann für eine generierende oder für eine variantenorientierte Erzeugung von Konstruktions- und Fertigungsunterlagen ausgelegt sein. Makros beziehungsweise dimensions- und gestaltvariable Benutzerlemente können die Verarbeitungsmöglichkeiten mit dem Ziel ergänzen, den Eingabeaufwand zu reduzieren. Geometrieverarbeitungsalgorithmen können zweidii-

---

[Photo: Geometrische Strukturen und Diagramme]

---

## Page 31

# Aufbau von CAD/CAM-Systemen

```mermaid
flowchart TD
    A[Anwenderalgorithmus]
    B[Daten und Programmaufrufe]
    C[Schnittstelle]
    D[Modellalgorithmus]
    E[Daten und Struktur]
    F[Daten]
    G[Modell]

    A -->|Daten| C
    B --> C
    C --> D
    C -->|Daten| F
    D --> E
    E --> G  
```

*Bild 2.3-7: Zusammenwirken von Modell- und Anwenderalgorithmen[6]*

Diemensional arbeiten und dabei Linien, Symbole oder Flächen verarbeiten; dreidimensionale Systeme können zusätzlich volumenorientierte Möglichkeiten bieten, *Bild 2.3-8*. Es ist auch eine Unterscheidung hinsichtlich analytisch beschreibbarer und analytisch nicht beschreibbarer Elemente vorzunehmen. Eine Kombination der unterschiedlichen Geometrieverarbeitungsmethoden kann in einem System teilweise oder vollständig realisiert sein.

---

## Page 32

# Aufbau von CAD/CAM-Systemen

```
+--------+---------+-------------+---------+
| Linien | Symbole | Flächen     | Volumen |
+--------+---------+-------------+---------+
|        |         |             |         |
| ----   |    ---  |    ---      |         |
| \      | |  |    |        +    | entfällt|
|   )    | ----    |        |    |         |
|        |         |        |    |         |
|        |         |         \   |         |
|        |         |          O  |         |
|  2D    |   2D    |     2D      |   2D    |
+--------+---------+-------------+---------+
|        |         |             |         |
| ~~~    |         |             |         |
|        |         |  :::::::::: |   +     |
|        |         |             |   |     |
|    O   |     O   |             |   |     |
|  ----  |   ----  | ===         |    \    |
|        |         | ===         |     O   |
|        |         | ===         |         |
|  3D    |   3D    |     3D      |   3D    |
+--------+---------+-------------+---------+
```

**Bild 2.3-8: Gliederung der Geometrieverarbeitung**

Die Kopplung zwischen CAD/CAM-Systemen kann mit Hilfe einer einzigen rechnerinternen Darstellung, über die jeweils spezifischen Koppelbausteine zwischen den Systemen oder über eine gemeinsame Datenbasis bei Beibehaltung der systemeigenen rechnerinternen Darstellungen vorgenommen werden, Bild 2.3-9. Ein erster Schritt zur Standardisierung von Kopplungen zwischen CAD/CAM-Systemen ist IGES (Initial Graphics Exchange Specification). Mit IGES wird ein Datenformat benutzt, das es erlaubt, geometrieorientierte Informationen von einem CAD/CAM-System zu einem anderen zu übertragen.

Zur Übertragung von Freiformflächendaten ist die VDA-FS-Schnittstelle entwickelt worden. Die Standardisierungsvorgänge für die Übertragung und Archivierung produktdefinierender Daten sind noch nicht abgeschlossen.

---

## Page 33

# Aufbau von CAD/CAM-Systemen

```mermaid
flowchart TB
    subgraph rechnerinterne Objektdarstellung (RID)
        A[System 1]
        B[System 2]
        C[System 3]
    end

    D[System 1] --> E[Kopplung]
    D -.->|RID 1| E
    E <--> F[System 2]
    F -.->|RID 2| F[Kopplung]
    D <--> G[Kopplung] <--> H[System 3]
    H -.->|RID 3| 
    F <--> I[Kopplung] <--> J[System 4]
    J -.->|RID 4| 
```

```mermaid
flowchart TB
    A[System 1] -.->|RID 1| B[Kopplung]
    B <--> C[gemein-\nsame\nDatenbasis] 
    C <--> D[Kopplung]
    D[System 3] -.->|RID 3|
    
    E[System 2] -.->|RID 2| F[Kopplung]
    F <--> C
    C <--> G[Kopplung]
    G[System 4] -.->|RID 4|
```

*Bild 2.9: Koppelungsmöglichkeiten für CAD/CAM-Systeme [3]*

---

## Page 34

# Aufbau von CAD/CAM-Systemen

## 2.4 CAD/CAM-Arbeitsplätze

CAD/CAM-Arbeitsplätze sind interaktive, bildschirmorientierte Bedienungsstationen von CAD/CAM-Systemen. Zu den Arbeitsmitteln gehören Hardwarekomponenten wie Ein- und Ausgabegeräte, aber auch Programme. Da CAD/CAM-Arbeitsplätze in zunehmendem Maße lokale Intelligenz besitzen und über eigene Rechner und Speicherperipherie verfügen und außerdem Funktionen hardwareorientiert ausgeführt werden, sind die Grenzen zwischen den einzelnen Komponenten fließend geworden.

Eine Klassifizierung verfügbarer CAD/CAM-Arbeitsplatzkonfigurationen ist nach mehreren Gesichtspunkten möglich [7]. Ein erstes Klassifizierungsmerkmal ist die dominierende Arbeitsaufgabe. Demzufolge gibt es grafische Bildschirmarbeitsplätze, Zeichenbrettarbeitsplätze, Plotterarbeitsplätze, Programmier- und Informationsarbeitsplätze sowie Mischarbeitsplätze. Jede dieser Arbeitsplatzarten ist durch eine spezielle Konfiguration der Ein-/Ausgabegeräte sowie durch eine entsprechende Software gekennzeichnet.

Ein zweiter Klassifizierungsgesichtspunkt für CAD/CAM-Arbeitsplätze ist der verfügbare Intelligenzgrad. So kann man zwischen nicht-intelligenten, intelligenten, aber nicht eigenständigen sowie autonomen CAD/CAM-Arbeitsplätzen unterscheiden, Bild 2.4-1. Das typische Beispiel eines nicht-intelligenten Arbeitsplatzes ist das grafische Bildschirmterminal, das lokal oder über Datenfernübertragung mit einem Rechner verbunden ist. Einige Ausführungen von Bildschirmterminal-Arbeitsplätzen verfügen über eine eigene Steuerung, die mehrere Ein- und/oder Ausgabegeräte bedienen kann. Die Verwendung nicht-intelligenter Terminals ist abhängig vom Antwortzeitverhalten des Rechnersystems. Dies wird durch den Time-Sharing-Algorithmus, die Anzahl der Terminals und den Umfang der zu bearbeitenden Aufgaben bestimmt.

Die nicht autonomen, intelligenten CAD/CAM-Arbeitsplätze enthalten eigene Mikroprozessoren. Mit dieser Rechnerleistung vor Ort können Funktionen, die besonders kurze Antwortzeiten benötigen, ausgeführt werden. Dazu gehören beispielsweise das Vergrößern und Verkleinern dargestellter Bilder (Zooming), das Verschieben von Bilddarstellungen auf dem Bildschirm (Pan), aber auch das Ausführen der Identifizierungsfunktion (Pick Function) und das Generieren und Editieren von Text. Durch derartige lokale CAD/CAM-Teilprozesse kann eine erhebliche Entlastung des Zentralrechners und ein insgesamt verbessertes Antwortzeitverhalten erreicht werden. Arbeitsplätze dieser Art müssen on-line an den Zentralrechner angeschlossen sein, weil der größte Teil der CAD/CAM-Software dort verarbeitet werden muß. Abhängig von dem lokalen Ausbau der Hardware und Software kann man CAD/CAM-Arbeitsplätze mit niedriger und hoher Intelligenz unterscheiden. Die Übergänge sind fließend und werden da-

```
            ┌──────────────────────────────────┐
            │ CAD/CAM-Arbeitsplätze            │
            ├──────────────────────────────────┤
            │ Eigenschaften:                   │
            │ - Interaktiv                     │
            │ - Bildschirmorientiert           │
            │ - Intelligente lokale Systeme    │
            └──────────────────────────────────┘
```

[illegible]

---

## Page 35

# Aufbau von CAD/CAM-Systemen

durch geprägt, daß der Wunsch nach kürzeren Antwortzeiten zu einer Verlagerung von immer mehr Basisfunktionen in den Arbeitsplatzrechner führt.

Ein hoher Intelligenzgrad von CAD/CAM-Terminals ist Voraussetzung für "Standalone"-CAD/CAM-Arbeitsplätze, die autonom CAD/CAM-Aufgaben bearbeiten können. Die Zentraleinheit, die Ein-/Ausgabe- und Speicherperipherie sowie die gesamte CAD/CAM-Software sind physikalisch im Arbeitsplatz vorhanden. Eine Schnittstelle zu einem Großrechner ist bei den meisten "Standalone"-Arbeitsplätzen vorgesehen. Eine Kopplung mit einem Zentralrechner muß aber nicht unbedingt on-line erfolgen. Sie kann bei der Anwendung von Datenbanken sowie bei der Inanspruchnahme von sehr rechenintensiven Berechnungsprogrammen wie beispielsweise Finite-Elemente-Programmen erforderlich sein. Zu dieser Kategorie von Arbeitsplätzen gehören auch die meisten CAD/CAM-Arbeitsplätze der unteren Preisklasse, die als Schreibtisch- oder als Arbeitsstations-Ausführung angeboten werden.

```
+--------------------------+-----------------------------+----------------------------------+
| Bildschrımterminal       | Intelligenter CAD/CAM-Arbeitsplatz | Autonomer CAD/CAM-Arbeitsplatz |
|--------------------------|-----------------------------|----------------------------------|
| CAD/CAM- u.              | CAD/CAM-Software            |                                  |
| Grafiksoftware           |                             |                                  |
|--------------------------|-----------------------------|----------------------------------|
| Speicher-                | Speicher-                   | Großrechner                      |
| peripherie               | peripherie                  |                                  |
| Zentral-                 | Zentral-                    |                                  |
| rechner                  | rechner                     |                                  |
| Ausgabe-                 | Ausgabe-                    |                                  |
| peripherie               | peripherie                  |                                  |
|--------------------------|-----------------------------|----------------------------------|
| Eingabe-                 | Eingabe-                    | Eingabe-                         |
| peripherie               | peripherie                  | peripherie                       |
| Controller               | Controller                  | Controller                       |
| Ausgabe-                 | Ausgabe-                    | Ausgabe-                         |
| peripherie               | peripherie                  | peripherie                       |
|--------------------------|-----------------------------|----------------------------------|
|                          | SP                          | SP                               |
|                          | Arbeitsplatz-               | Arbeitsplatz-                    |
|                          | rechner                     | rechner                          |
|                          | Grafiksoftware              | CAD/CAM- u.                      |
|                          |                             | Grafiksoftware                   |
+--------------------------+-----------------------------+----------------------------------+
```

**Bild 2.4-1:** Gliederung von CAD/CAM-Arbeitsplätzen  
nach dem Intelligenzgrad [7]

Ein weiteres Kriterium bei der Klassifizierung der CAD/CAM-Arbeitsplätze ist ihre Variabilität. So werden die Arbeitsplätze als feste, schlüsselfertige Lösung angeboten oder sie können durch Zusammenstellen von einzelnen Komponen-

*Seite 25*

---

## Page 36

# Aufbau von CAD/CAM-Systemen

Die schlüsselfertigen CAD/CAM-Arbeitsplätze können auch einen bestimmten Variabilitätsgrad aufweisen, indem verschiedene Alternativen für die einzelnen Komponenten auswählbar sind. Während die schlüsselfertigen CAD/CAM-Arbeitsplätze durch eine kompakte Bauweise und durch eine Abstimmung aller Komponenten geprägt sind, bieten die frei konfigurierbaren Arbeitsplätze mehr Flexibilität an, können aber einen zusätzlichen Installations- und Anpassungsaufwand für den Anwender verursachen.

Bei einer Gliederung von CAD/CAM-Arbeitsplätzen ist auch ihre Integrationsfähigkeit zu beachten. Die meisten verfügbaren Arbeitsplätze sind offen, das heißt sie verfügen über bekannte Hardware- und Software-Schnittstellen. Eine kleine Anzahl von Standalone-Arbeitsplätzen der unteren Preisklassen ist nur auf eine bestimmte Anwendung abgestimmt. Bei ausbaufähigen Arbeitsplätzen können die Hauptspeicherkapazität, die periphere Speicherkapazität sowie der Datenbestand und die Software erweitert werden.

Die wichtigste Komponente eines grafisch-interaktiven CAD/CAM-Arbeitsplatzes ist der grafische Bildschirm. Als Bildschirme werden Speichersichtgeräte, bildwiederholende Vektorsichtgeräte und Rastersichtgeräte eingesetzt. Farbrastersichtgeräte werden zunehmend bevorzugt, weil sie Farbdarstellungen in Form von Linien und Flächen vornehmen können. Die Auflösung, das ist die Anzahl der adressierbaren Rasterpunkte, ist mit etwa 1024 x 1024 ausreichend. Der Kontrast ist hoch. Prinzipiell kann ein Flackern des Bildes bei Rastersichtgeräten vermieden werden, weil der Bildwiederholungsspeicher so ausgelegt ist, daß alle darstellbaren Punkte ständig angezeigt werden können. Es sollte jedoch eine Bildwiederholungsfrequenz von mindestens 60 Hz verwendet werden, um auch bei hellen Flächen ein ruhiges Bild zu erhalten, Bild 2.4-2.

Zu erwähnen sind noch die bildwiederholenden Vektorbildschirme mit analogen Manipulationsmöglichkeiten der Grafik, sogenannte 3D-Displays, die für spezielle Anwendungen wie Bewegungssimulation oder Kollisionsprüfung besonders vorteilhaft sein können.

Die Mehrzahl der CAD/CAM-Arbeitsplätze ist mit einem grafischen und einem alphanumerischen Bildschirm ausgestattet. Bei diesen Zweibildschirmarbeitsplätzen werden verschiedene Anordnungen der Bildschirme benutzt, wobei sich die Anordnung des alphanumerischen Bildschirms links von der Arbeitsperson durchgesetzt hat, Bild 2.4-3. Andere bemerkenswerte Anordnungen bestehen aus zwei grafischen Bildschirmen. Eine weitere Lösung sieht den Einbau eines alphanumerischen Sichtgeräts anstelle eines Eingabetabletts vor, wodurch eine dynamische Menüveränderung möglich ist.

---

## Page 37

# Aufbau von CAD/CAM-Systemen

![Technische Zeichnung](aufbau.png)  

**Bild 2.4-2:** Vergleich monochromer und farbiger Darstellungen mit Rasterdisplays

[Zeichnungen von Kupplungswelle mit Flanschlager, erstellt mit TECHNOVISION CAD SYSTEM T2000]

---

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 38

# Aufbau von CAD/CAM-Systemen

![Photo: Bildschirmarbeitsplatz TECHNOVISION mit Eingabetablett](embedded-image)

**Bild 2.4-3: Bildschirmarbeitsplatz TECHNOVISION mit Eingabetablett**

Zur Eingabe werden neben alphanumerischen Tastaturgeräten und Funktionstastaturen grafische Eingabegeräte verwendet. Dazu gehören in Zusammenhang mit den Eingabetabletts die Eingabestifte. Eingabestifte können einerseits zur Auswahl von Menükonmandos auf dem Eingabetablett verwendet werden, andererseits aber auch zum Identifizieren grafischer Elemente auf dem Bildschirm. Dazu wird mit dem Eingabestift eine Marke auf dem Bildschirm verschoben, indem der Stift auf dem Eingabetablett bewegt wird. Auf diese Weise können prinzipiell auch freihändig gezeichnete Linien auf dem Bildschirm dargestellt werden. Andere Eingabegeräte sind beispielsweise Lichtgriffel, Maus und Digitalisierer.

Im Zusammenhang mit verstärkten Dezentralisierungsbestrebungen beim Einsatz von Datenverarbeitungsanlagen und dem zunehmenden Umfang an Programmen und Daten bei CAD/CAM-Systemen, insbesondere bei integrierten Systemen, ist die Verteilung von Funktionen oder die Verteilung von Datenbanken auf mehrere Rechner zu berücksichtigen. Entsprechend werden neben

Seite 28

---

## Page 39

# Aufbau von CAD/CAM-Systemen

Die Übertragung der Informationen zwischen den Einzelrechnern kann über lokale Netze oder mittels Einrichtungen zur Datenfernübertragung erfolgen. Von besonderer Bedeutung für CAD/CAM-Anwendungen sind die lokalen Netzwerke (Local Area Networks, LAN), deren Wirkungsbereich geografisch auf ein Gebäude oder ein Firmengelände beschränkt ist. Zur Zeit gibt es viele lokale Netzwerkkonzepte, die eine Kopplung von Geräten eines einzelnen Herstellers oder von verschiedenen Herstellern ermöglichen. Als Übertragungsmedium stehen verdrillte Kupferkabel, Telefonleitungen, Koaxialkabel und Lichtwellenleiter zur Verfügung. Während die Telefonleitungen Geräte mit einer Übertragungsrate von bis zu 1 MBit/s verbinden können, ermöglichen die Koaxialkabel höhere Übertragungsraten und größere Entfernungen zwischen den Stationen (maximal etwa 2,5 Kilometer). Für CAD/CAM-Anwendungen gewinnen wegen der hohen Datenraten, der weiteren Verstärkerabstände sowie wegen der Immunität gegen externe Störungen die Lichtwellenleiter (LWL) an Bedeutung. Bei den Koaxialkabeln und bei den LWL unterscheidet man Basisband- (bis 10 MBit/s) und Breitbandübertragungen (über 10 MBit/s). Obwohl die Breitbandnetze für CAD/CAM-Anwender interessanter sind, da insgesamt in einer Zeiteinheit mehr Daten übertragen werden können, stehen deren Einsatz noch die sehr hohen Kosten entgegen.

Gründe für die zunehmende Anwendung von CAD/CAM-Systemen auf Microcomputern beziehungsweise Personalcomputern liegen in der Verfügbarkeit der Rechnerleistung vor Ort, den preisgünstigen Einstiegsmöglichkeiten, einfacher Installation und der Entbehrlichkeit klimatisierter Räume. Die Wortlängen der Prozessoren sind meistens 16/32 Bit. Die verfügbaren Zentralseicher sind allgemein noch begrenzt. Als Zusatzprozessoren sind Grafik- und schnelle Arithmetikprozessoren im Einsatz. Als Massenspeicher stehen Floppies und Winchesterplatten zur Verfügung. Die grafische Peripherie entspricht im wesentlichen den bei CAD/CAM-Systemen bekannten Geräten. Die Erweiterbarkeit von 2D auf 3D ist wegen eingeschränkter Rechnerleistung nur vereinzelt gegeben. Die gleiche Beschränkung gilt hinsichtlich der Entwicklung von zusätzlicher Anwendungssoftware.

---

## Page 40

# Aufbau von CAD/CAM-Systemen

[Page is mostly blank]

---

*30*

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 41

# Zeichnungserstellung und geometrisches Modellieren

## 3 Zeichnungserstellung und geometrisches Modellieren

### 3.1 Methoden

Der Zusammenhang zwischen Konstruieren und Geometrieverarbeitung ist durch die rechnerunterstützte Arbeitsweise deutlicher geworden als beim konventionellen Konstruieren. Zwischenergebnisse und Ergebnisse von Konstruktionsvorgängen werden in zwei- oder dreidimensionalen geometrischen Modellen abgebildet. Je höher die Leistungsfähigkeit der Software zur Geometrieverarbeitung ist, um so stärker verändert sie die Konstruktionstätigkeiten.

Als geometrisches Modellieren bezeichnet man den vollständigen, mehrstufigen Vorgang, der von einer gedanklichen Vorstellung ausgeht und die rechnerinterne Darstellung von Objekten erzeugt, _Bild 3.1-1_.

```mermaid
flowchart TD
    A[geometrische Beschreibung \n (2D und 3D)] --> B[Erzeugung von \n 2D- und 3D-Modellen]
    B --> C[2D- und 3D-\nModell]
    C --> D[2D- und 3D-\nVerarbeitung]
    D --> E[2D- und 3D-\nErgebnisdarstellung]
```

_Bild 3.1-1: Grobstruktur eines integrierten 2D/3D geometrischen Modellierers_

---

## Page 42

# Zeichnungserstellung und geometrisches Modellieren

1. Entwicklung einer Abbildung für einen Körper, mit der die geometrischen Zusammenhänge vollständig und logisch strukturiert werden können.

2. Analytische und numerische Aufbereitung der Abbildung.

3. Umsetzung in eine symbolhafte und algorithmierbare Darstellungsform.

4. Festlegung von Verfahren zur Umsetzung in ein rechnerinternes Modell.

5. Definition einer Kommunikationsschnittstelle zum Festlegen, Modifizieren und Interpretieren der rechnerinternen Darstellung.

Je mehr geometrische Modellierfunktionen durch ein System zur Verfügung gestellt werden, um so sinnvoller können Konstruktionsvorgänge unterstützt werden. Für das Zusammenwirken von zwei- und dreidimensionalen Systemen beziehungsweise Systembestandteilen können Kopplungen oder eine Integration vorgenommen werden. Dabei können Daten von dem 3D-System an das 2D-System übergeben werden, um beispielsweise eine Bemaßung einer mit dem 3D-System erzeugten Ansicht eines Bauteils durchzuführen. Die Übergabe von 2D-Daten an das 3D-System kann erfolgen, um beispielsweise ein Profil, ausgehend von einer vorgegebenen Kontur oder Fläche, zu generieren. Während bei der Kopplung die jeweiligen Systeme verlassen und das andere System gestartet werden muß, um mit den gelieferten Daten zu arbeiten, können die Funktionen zwei- und dreidimensionaler Geometrieverarbeitung bei einem integrierten System ohne Systemwechsel ausgeführt werden, wodurch die Benutzerfreundlichkeit wesentlich erhöht wird.

Eine Einteilung der zwei- und dreidimensionalen Geometrieverarbeitungsmöglichkeiten enthält **Bild 3.1-2**. Es stellt neben der Unterscheidung in 2D und 3D zusätzlich eine Gliederung in analytisch beschreibbare und analytisch nicht beschreibbare Geometrie dar. Analytisch beschreibbare Geometrie ist durch die Verwendung von Gleichungen für geometrische Elemente wie Gerade, Kreis, ebene Fläche und Zylindermantelfläche gekennzeichnet. Mit analytisch nicht beschreibbarer Geometrie können approximierend oder interpolierend freigeformte Kurven und Flächen dargestellt werden. Je nach Systemauslegung können die Geometriearten getrennt oder gemeinsam angewendet werden. Die CAD/CAM-Systemarchitektur ist um so aufwendiger und komplexer, je größer der Vorrat unterschiedlicher geometrischer Elemente ist.

---

## Page 43

# Zeichnungserstellung und geometrisches Modellieren

Bezüglich des Verarbeitungsprinzips unterscheiden sich geometrische Modellierer nach dem Varianten- und Generierungsverfahren. Während bei Generierungsverfahren die Gesamtgestalt elementeweise neu aufgebaut wird, liegt bei Anwendung der Variantentechnik bereits ein Modell des Objekts vor.

```
analytisch beschreibbar               analytisch nicht beschreibbar

+---------+   +----+-----+          
|         |   |          | 
|         |   |          | 
+---------+   +---------+  

        Flächen

    +---------+
    |         |
    |         |
----+         +----
    |         |
    +---------+

          Konturen

 ----              ____  
|      \          /       \  
|       \        /          \
|        ------         

```

*Bild 3.1-2: Analytisch beschreibbare und analytisch nicht beschreibbare Geometrieverarbeitung*

Diese Modelle beschreiben sogenannte Komplexteile \[8\], die fiktive Werkstücke oder Baugruppen sind und alle geometrischen und technologischen Eigenschaften einer Teilefamilie in sich vereinigen. Am häufigsten werden Komplexteile aus einer Gruppe geometrisch ähnlicher Bauteile gebildet.

Dabei wird festgelegt, aufgrund welcher Parameterwerte und in welchem Parameterspielraum die einzelnen Varianten der Gruppe gebildet werden können. Durch die Eingabe aktueller Parameter wird im Anwendungsfall aus einer Komplexteilbeschreibung eine reale Bauteilzeichnung. Unter der Voraussetzung, daß das darzustellende Bauteilspektrum in Gruppen eingeteilt und für jede Gruppe

---

## Page 44

# Zeichnungserstellung und geometrisches Modellieren

das Komplexteil beschrieben werden kann, stellt das Verarbeitungsprinzip eine rationelle Methode dar. Das Verfahren versagt, sobald in einer Variante ein geometrischer Sachverhalt dargestellt werden soll, der im Komplexteil nicht berücksichtigt wurde. In der Praxis ist die reine Variantenkonstruktion selten anzutreffen, da ständig Änderungen aufgrund von Kundenwünschen oder Fertigungsvoraussetzungen berücksichtigt werden müssen. Daher bieten fast alle CAD/CAM-Systeme, die nach dem Variantenverfahren arbeiten, eine Möglichkeit, die erzeugte Variante anschließend grafisch interaktiv zu verändern. Das Prinzip der Komplexteilbildung ist in **Bild 3.1-3** dargestellt.

```
     ┌──────┐       ┌─────┐
     │      │       │     │
     │      │       │     │
  ┌──┴───┐  ┌──┴───┐  ┌──┴───┐
  │      │  │      │  │      │
  │      │  │      │  │      │
  └──────┘  └──────┘  └──────┘

     Teilefamilie
 
        ┌───────┐
        │       │
        │       │
     ┌──┴─────┐ │
     │        │ │
     │ Komplex│ │
     │        │ │
     └────────┘ ┘

      Komplexteil
```

**Bild 3.1-3: Komplexteilbildung für die Variantenkonstruktion**

Im Gegensatz zum Variantenverfahren arbeitet das Generierungsverfahren auf der Grundlage im System definierter und verarbeitbarer geometrischer Elemente in der Form, daß für jede neue Zeichnung die Elemente ausgewählt und mit-

---

## Page 45

# Zeichnungserstellung und geometrisches Modellieren

einander verknüpft werden. Bei 2D-Systemen sind dies Elemente wie Strecken, Kreisbogen, Kreise oder ebene Flächen, bei 3D-volumenorientierten Systemen werden beispielsweise Quader, Zylinder oder Kegelstümpfe verwendet. Die Beschreibung eines Bauteils erfolgt dabei durch Zerlegen eines realen Objektes in die vom System verarbeitbaren Elemente und deren Verknüpfung. Die Komplexität der Bauteile ist bei diesem Verfahren nur durch die verarbeitbaren Elemente und deren Verknüpfungsmöglichkeiten bestimmt. Diese Art der Geometrieverarbeitung ist bei den meisten CAD/CAM-Systemen anzutreffen. Die prinzipielle Vorgehensweise beim Generierungsprinzip ist in Bild 3.1-4 veranschaulicht.

```plaintext
+---------------------------+---------------------------+
| zeichnungsorientiertes    | werkstückorientiertes     |
| Prinzip                   | Prinzip                   |
+---------------------------+---------------------------+
| Dimensionierung von       | Dimensionierung von       |
| Elementen                 | Elementen                 |
|                           |                           |
|  ---   /_\   O   O/C      |   ---   /_\   O           |
|                           |                           |
+---------------------------+---------------------------+
| Verknüpfung von Bildelementen | Verknüpfung von Formelementen |
|                           |                           |
| [Rectangle with arrows]   | [3D shapes with arrows]   |
|                           |                           |
+---------------------------+---------------------------+
| Generierung der Zeichnung | Generierung der Zeichnung |
|                           |                           |
| [Drawing symbols]         | [Drawing symbols]         |
|                           |                           |
+---------------------------+---------------------------+
```

_Bild 3.1-4: 2D- und 3D-Generierungsprinzip[9]_

---

## Page 46

# Zeichnungserstellung und geometrisches Modellieren

Für eine große Zahl von Anwendungen sind zweidimensionale Bearbeitungsmöglichkeiten ausreichend. Dazu gehört die Bearbeitung von Schema- und Werkstattzeichnungen. Zweidimensionale Geometrieverarbeitung kann kanten- oder flächenorientiert durchgeführt werden. Bei der Beschreibung und Verarbeitung von Kanten werden Konturzüge aufgebaut, die in ihrer Gesamtheit Ansichten von Bauteilen beschreiben. Das Schraffieren eines geschlossenen Konturzuges ist nur möglich, wenn nach dem Identifizieren einer Kontur mittels automatischer Konturverfolgung auch die anderen Konturelemente gefunden werden. Ist diese Funktion nicht vorhanden, muß die Information Konturelement für Konturelement vom Benutzer eingegeben werden. Bei einer 2D-flächenorientierten Beschreibung sind mengentheoretische Operationen wie Vereinigung, Durchschnitt und Differenz möglich. Der Eingabeaufwand kann dabei reduziert werden, und die für das Schraffieren erforderlichen Informationen sind durch die Zugehörigkeit der Konturelemente zu Flächen bereits vorhanden.

Die Modellformen für dreidimensionale Geometrieverarbeitung sind Kanten-, Flächen- und Volumenmodelle, Bild 3.1-5. Die Modelle können in Form von endlicher Gestalt mit bestimmter Position der Elemente ausgelegt sein. Diese Form wird auch als "Boundary Representation" bezeichnet. Eine andere Möglichkeit besteht darin, eine prozedurale Abbildung vorzunehmen. Dafür wird der Begriff "Constructive Solid Geometry" verwendet, bei der die Bauteile nicht als endliche Geometrie und in ihrer tatsächlichen räumlichen Lage, sondern nur in Form von Vorschriften, die zu ihrer Definition und Position führen, abgespeichert werden.

```
    +--------------+
    |              |
    |  B)          |
    |              |
    |   +-------+  |
    |   |       |  |
    +---+-------+--+
        |       |
    +---+-------+--+
    |   |       |  |
    |   +-------+  |
    |              |
    +--------------+

    +--------------+
    |              |
    |  A)          |
    |              |
    |   +-------+  |
    |   |       |  |
    +---+-------+--+
        |       |
    +---+-------+--+
    |   |       |  |
    |   +-------+  |
    |              |
    +--------------+

    +--------------+
    |              |
    |  C)          |
    |              |
    |   +-------+  |
    |   |       |  |
    +---+-------+--+
        |       |
    +---+-------+--+
    |   |       |  |
    |   +-------+  |
    |              |
    +--------------+
```

*Bild 3.1-5: Kanten-, Flächen- und Volumenmodelle*

36

---

## Page 47

# Zeichnungserstellung und geometrisches Modellieren

Kantenorientierte Modelle ermöglichen im dreidimensionalen Raum einen schnellen Aufbau der zu beschreibenden Geometrie, haben aber den Nachteil, daß Schnitt- und Visibilitätstechniken nur begrenzt angewendet werden können.

Bei flächenorientierten Modellen unterscheidet man zwei Darstellungsformen. Zum einen kann jede im Modell verwendete Fläche durch eine Anzahl ebener Flächen (Dreieck- oder Rechteckflächen) approximiert werden, Bild 3.1-6, zum anderen können Flächen zweiter Ordnung und beliebig geformte Flächen zugelassen sein. 

Bei Verwendung ebener Flächenelemente sind die Algorithmen sehr einfach, aber es muß eine große Anzahl von Daten verarbeitet und gespeichert werden. Außerdem entspricht die grafische Darstellung aufgrund der vorgenommenen Facettierung nicht dem wirklichen Aussehen der Objekte.

```
               ____
             /_____\   
            /_|___|_\
           //|     |\\
          // |     | \\
---------++--+-----+--++-------
          \\ |     | //
           \\|     |//
            \|_____|\  
```

*Bild 3.1-6: Flächenapproximation*

---

## Page 48

# Zeichnungserstellung und geometrisches Modellieren

analytisch beschreibbaren Grundkörpern und der Anwendung von Zylinder-, Kegel-, Torus- und Kugelflächen aufwendigere Algorithmen benötigt, aber es werden weniger Daten verarbeitet und die bildliche Darstellung entspricht mehr der Wirklichkeit. Bei komplexen Körpern kann sich die in der Facettenbeschreibung erforderliche Datenmenge rechenezeitverlängernd auswirken.

Bei der Volumenbildung durch Flächenvereinigung werden alle am Aufbau eines Volumens beteiligten Flächen durch eine mengentheoretische Vereinigungsoperation zusammengefaßt. Eine zweite Möglichkeit besteht darin, Basiskörper mengentheoretisch miteinander zu verknüpfen, **Bild 3.1-7**. Im Bild sind die Vereinigung der Flächen zu Basiskörpern und die Differenzbildung der Basiskörper dargestellt.

```mermaid
graph TD;
    A[" "] --> C["U"]
    B[" "] --> C
    C --> D[" "]
    C --> E[" "]
```

**Bild 3.1-7:** Methoden der Volumenbildung [10]

---

## Page 49

# Zeichnungserstellung und geometrisches Modellieren

## 3.2 Aufbau und Wirkungsweise eines Grundsystems

### 3.2.1 Grundfunktionen zur Herstellung technischer Zeichnungen

Bei der Anwendung eines integrierten 2D/3D-Systems sind eine Reihe von gemeinsamen Funktionen vorhanden. Beim Stand der Technik liegt der Schwerpunkt in der Anwendung von zweidimensionalen Verarbeitungsmöglichkeiten. Die Systemarchitektur kann aber bereits auf eine wechselseitige Nutzung zwei- und dreidimensionaler Funktionen ausgerichtet sein, Bild 3.2.1-1. Für die zweidimensionale Geometrieverarbeitung sind folgende Aufgabenstellungen vorhanden:

- Generierende Erzeugung technischer Zeichnungen und von Schaltplänen,
- Variantenerzeugung,
- Wiederverwendung bestehender Zeichnungsdaten,
- Verwendung von Normteildaten,
- Herstellung von isometrischen Darstellungen,
- Erzeugung von Stücklisten,
- Kopplung mit Berechnungs-, Arbeitsplanungs- und NC-Programmieraufgaben, u.a. durch Nutzung von Entscheidungstabellentechniken,
- Vorbereitung von Eingabedaten für die 3D-Geometrieverarbeitung,
- Ergebnisdarstellung für 3D-Geometrieverarbeitung,
- Integration von Text und Grafik zu Dokumentationszwecken.

Die Erzeugung technischer Zeichnungen wird mit Hilfe der verfügbaren geometrischen Elemente des Systems durchgeführt. Elemente und ausführbare Funktionen werden auf dem Eingabetablett durch einen Eingabestift identifiziert und damit aktiviert. Eine Alternative zu dieser Eingabetechnik besteht in der Nutzung des Bildschirms zur Auswahl der Elemente und Funktionen. Besonders vorteilhaft hierfür ist die Verfügbarkeit einer Multiwindow-Technik.

---

## Page 50

# Zeichnungserstellung und geometrisches Modellieren

```mermaid
flowchart TB
    A(Benutzerprogrammdialog) --> B(Grafik-Dialogschnittstelle)
    C(Benutzerprogramm) --> A
    C --> E(Austausch von Daten mit anderen CAD/CAM-Systemen)
    D(Datenbankabfragen) --> B
    B --> F(2D/3D Kern-Software Anwendungen)
    F --> N(FORTRAN-Schnittstelle)
    F --> O(IGES-Prozessor)
    F --> P(Variablenkonstruktion)
    F --> Q(Arbeitsplanung)
    F --> R(CNC-Schnittstelle)
    F --> S(Stücklistenerstellung)
    F --> T(Entscheidungstabellen)
    F --> U(Normteile)
    F --> V(Tex und Grafik)
    F --> W(Textverarbeitung)
    F --> G(Schnittstelle zur rechnerinternen Darstellung)
    F --> H(Schnittstelle zur Archivdatenbank)
    G --> I(2D/3D-Daten)
    H --> J(Produktdaten)
```

**Bild 3.2.1-1: Systemarchitektur eines integrierten CAD/CAM-Systems**

Der Bildschirm erlaubt dabei einen dynamischen Menüwechsel. Bei Anwendung eines Eingabetabletts mit Menükarten kann der vollständige Dialogumfang für eine Aufgabenstellung auf einen Blick erfaßt werden. Farbige Unterteilungen unterstützen dabei die schnelle Orientierung bei der Menüauswahl. Durch Kartenwechsel können andere Aufgaben bearbeitet werden, Bild 3.2.1-2.

---

Seite 40

---

## Page 51

# Zeichnungserstellung und geometrisches Modellieren

## Tabellenlayout für die Eingabe, Beispiel: TECHNOVISION

| SYSTEMFUNKTIONEN | FUNKTIONSWORT | Eingabe                         | Technische Angaben      |
|------------------|---------------|---------------------------------|-------------------------|
| Zeichnung        | LKW-FUNKTION  | Ja                              | Nein                    |
|                  | Mögliche Nützer| Eingabe-Feld                    |                         |
| Linie            | Linie         | Eingabe-Technik                 |                         |
| Kreis            | Kreis         | Erstellen                       |                         |
| Punkt            | Punkt         | Verschieben                     |                         |
| [illegible]      |               |                                 |                         |
| 3D-Modul         | [illegible]   |                                 |                         |

## TECHNISCHE ANGABEN

```plaintext
  ______________________________________
 |                                      |
 | Technique: SPQ_I R1_R1.P P.P=0       |
 |           P.R.P P.P-0                |
 |           P.B.M [illegible]          |
 |                                      |
 | Ein: - Spec.                         |
 |                                      |
 |______________________________________|
```

[Photo: TECHNOVISION logo and copyright information]

---

## Page 52

# Zeichnungserstellung und geometrisches Modellieren

Zur Herstellung technischer Zeichnungen kann mit den geometrischen Elementen Punkt, Gerade, Parallele, Tangente, Kreis, Kreisbogen, Verrundung beziehungsweise Kreisbogen­tangente, Ellipse und Ellipsenbogen sowie Spline gearbeitet werden. Zur Vereinfachung von diagrammartigen Darstellungen verwendet man variable Rechtecke. Es können Äquidistanten und Durchdringungskurven erzeugt werden. Zur Manipulation zählen die Editierung von Konturelementen wie auch die Ausführung von Translationen und Rotationsvorgängen. Durch einfache und mehrfache Duplizierung wird Eingabebauaufwand eingespart. Beim Duplizieren können auch Symmetrieachsen zum Spiegeln verwendet werden. Verlängerungs- und Ausrichteoperationen vereinfachen die Geometrieeingabe. Mittels Schraffur, Bemaßung und Beschriftung können technische Zeichnungen vervollständigt werden. Variantenmethoden und die Herstellung isometrischer Darstellungen aus 2D-Beschreibungen bieten zusätzliche Rationalisierungsmaßnahmen. Durch Schichtentechnik erzielt man Bearbeitungsvereinfachungen, wenn beispielsweise unterschiedliche Bemaßungsmethoden oder unterschiedliche Sprachen für die Beschriftung in austauschbaren Schichten gespeichert sind. Die Gruppentechnik erlaubt eine Zusammenfassung geometrischer Elemente und ihre gemeinsame Verarbeitung. Am Beispiel einer Maschinenbauzeichnung wird im folgenden die Vorgehensweise und Arbeitstechnik bei Anwendung der 2D-Funktionen des integrierten 2D/3D-Systems TECHNOVISION beschrieben.

Für den Aufbau einer Zeichnung eines Lagerbocks können mit Hilfe von Basisgeometrien, der Nutzung von Paralleldefinitionen und relativen Koordinaten zunächst die Anschlußgeometriedaten festgelegt werden, **Bild 3.2.1-3a**.

```
        4

        O
       / \
      /   \
     /     \
    /       \
---2---------2-------------------

                   3

  2

  |
  |
  |
  v

  2       2

  +-------+

  |       |

  +-------+

        1

```

_Bild 3.2.1-3a_

---

## Page 53

# Zeichnungserstellung und geometrisches Modellieren

Durch Veränderung der eingegebenen Geometrieelemente und durch Einfügen von Mittellinien wird der Gestaltungsvorgang fortgesetzt. Dabei kann jede erzeugte Linie auch als Hilfsgeometrie für die Erzeugung neuer Elemente verwendet werden, Bild 3.2.1-3b.

```plaintext
          ┌──────────────┐         ┌───┐
          │              │         │ · │
┌─────────┘              └─────────┘   └─────────┐
│                      2                        │
│                                               │
│                                               │
│            1                                  │
└────────────┬───┬───────┬───┬───────────┬──────┘
             │   │       │   │           │
             │   │       │   │           │
             2   │       1   │           2
                 │           │
                 │           │
                 │           │
```

_Bild 3.2.1-3b_

Die Durchführung von Rundungsoperationen und Tangentenerzeugung schließt den zweidimensionalen Beschreibungsvorgang für das Beispiel ab, Bild 3.2.1-1c.

```plaintext
     ┌─────┐   
     │ ·   │   
     └○────┘   
     2   2   

     ┌─────────┐
     │ 1       │
┌────┘  ┌─────┐└────┐
│    3  │     │ 3   │
├───────┴─────┴─────┤
│                   │
```

_Bild 3.2.1-1c_

---

## Page 54

# Zeichnungserstellung und geometrisches Modellieren

Die Innenkonstruktion wird analog zur Außenbeschreibung vorgenommen, **Bild 3.2.1-3d**. Die Schraffur wird durch folgende Parameter gesteuert: Schraffurart, Winkelbestimmung, Linienabstand und Identifizierung von Konturelementen.

```
   ,-----------,
--|           |
  |          <|--- 
  |           |
  |           |
  |      .-   |
  |     /     |
  '--/-------\|
```

*Bild 3.2.1-3d*

Die dazugehörige Bemaßung wird durch Auswahl der Bemaßungsart, Identifizierung von Geometriepunkten und der Lagebestimmung der Maßlinie festgelegt, **Bild 3.2.1-3e**. Beschriftung und Anordnung der Maßlinien erfolgt nach Zeichnungsnorm. Mit Hilfe von Sonderbemaßungen wie verkürzte Durchmesserbemaßung oder tabellarischer Bemaßung sowie durch Textzusätze ist eine Anpassung an unterschiedliche Aufgabenstellungen möglich.

```
       +----+
       |    |
       |    |
+------+    +--+
|  P12       P4
|              |
+--------------+
|  /  50°   6  |
O /------------+
```

*Bild 3.2.1-3e*

---

## Page 55

# Zeichnungserstellung und geometrisches Modellieren

Durch die bereits erwähnte Schichtentechnik können die Bestandteile der technischen Zeichnung getrennt gehalten und je nach Bedarf für die Ausgabe zu zusammengestellt werden. Insbesondere von Interesse sind in diesem Zusammenhang die Möglichkeiten, Baugruppen und Einzelteile darzustellen, Stücklisten zu erfassen und abspeichern zu können, Bild 3.2.1-3f.

```mermaid
flowchart TD
    A[3. Schicht: Schrafur] --> B
    B[6. Schicht: Einzelteile] --> C
    C[5. Schicht: Stückliste] --> D
    D[4. Schicht: Bemaßung] --> E
    E[2. Schicht: Beschriftung] --> F
    F[1. Schicht: Geometrie]
```

_Bild 3.2.1-3f: Schichtentechnik_

Mit Hilfe von sogenannten Funktionsmakros können in dem System TECHNOVISION Eigenschaften der Variantenkonstruktion ausgenutzt werden. Durch Menüeingabe eines Befehles wird zunächst die Verarbeitung der Anweisung veranlaßt, außerdem können die Befehle aber auch in Form eines Protokolls gespeichert werden. Dadurch entsteht eine Art prozedurales Makro, Bild 3.2.1-4. Bei der Anwendung eines Funktionsmakros erfolgt die Auswahl durch ein vom Benutzer zuvor definiertes Symbol auf dem Eingabetablett. Nach dem Einlesen des Makros in das System wird durch den Makrointerpreter die Verarbeitung im Rahmen der aktuellen Zeichnung ermöglicht.

Häufige Anwendung finden Funktionsmakros bei der Auslegung des Zeichnungslayout. Dazu gehören die Formatwahl, das Einblenden des Zeichnungsrahmens und das Herstellen von Stücklisten. Infolge der Möglichkeit, die Funk…

---

## Page 56

# Zeichnungserstellung und geometrisches Modellieren

```mermaid
flowchart TB
    A[Gerade durch 2 Punkte] -->|Definition| B[Makroerzeugung und -ausführung]
    A -->|Nutzung| C[Funktionsausführung]
    B --> D((FUNKTIONS-MAKRO))
    C --> E((OBJEKT))
```

*Bild 3.2.1-4: Herstellung und Anwendung von Funktionsmakros mit TECH2D*

tionsmakros parametrisieren zu können, sind Standardeile und Symbole variabel gestaltbar. Als Parameter können feste Werte, aber auch Formeln verwendet werden. *Bild 3.2.1-5* enthält ein Beispiel für die Anwendung von Funktionsmakros.

Besonders komfortabel sind Varianten anwendbar, die bei Änderung eines oder mehrerer Parameter eine automatische Umgestaltung von gezeichneten Objekten durch gleichzeitige Änderung der damit verbundenen Geometrien zuläßt. Diese Varianten werden durch assoziative Bemaßungstechnik ermöglicht. In einer normal erzeugten, abgespeicherten Zeichnung wird durch die assoziative Bemaßung eine Manipulationsvorschrift beliebig oft angesprochen und ausgeführt, *Bild 3.2.1-6*.

---

## Page 57

# Zeichnungserstellung und geometrisches Modellieren

| A   | B  | C   | L  |
|-----|----|-----|----|
| 30  | 70 | 15  | 60 |
| 30  | 60 | B/4 | 60 |
| 30  | 50 | B/2 | 60 |
| 25  | 40 | B/4 | 55 |
| 22.5| 37 | 10  | 40 |
| 21  | 35 | 8   | 35 |

![Image: Beispielhafte Anwendung eines Funktionsmakros mit TECH2D.]

Bild 3.2.1-5: *Beispielhafte Anwendung eines Funktionsmakros mit TECH2D.*

```
    o-----o-----o
    / \   / \   / \
 o----o----o----o
 |    90°   20 120° 
o-----------o
```

Bild 3.2.1-6: *Anwendung assoziativer Bemaßung mit TECH2D.*

Symbole sind gezeichnete Objekte beliebiger Komplexität, die frei positionierbar und skalierbar sind. Sie können grafisch oder mittels alphanumerischer Zeichen in das Menüfeld aufgenommen werden und sind dadurch einfach wie Systembefehle ansprechbar. Zur Handhabung von Symbolen ist eine Möglichkeit geschaffen worden, die dem sogenannten Master-Instance-Prinzip entspricht. Ein Symbol wird dazu zunächst als Urbild abgelegt. Bei seiner Anwendung kann die Information des Urbildes nur gelesen werden und wird gemeinsam mit der

Seite 47

---

## Page 58

# Zeichnungserstellung und geometrisches Modellieren

```mermaid
flowchart TD
    A[Computer/Monitor] --> B[aktuelles Objekt]
    B -->|lesen - schreiben| C[aktuelles Objekt im Massenspeicher]
    B -->|nur lesen| D[virtuelle Kopie]
    D -->|nur lesen| E[Urbild der Kopie im Massenspeicher]
    B --> Arbeitsspeicher
    C & E --> Massenspeicher
```

**Bild 3.2.1-7:** Symbolhandhabung mit TECH2D

aktuellen Objektdarstellung in Form einer virtuellen Kopie verwendet. In der Langfristspeicherung des eigentlichen Objekts wird dadurch kein zusätzlicher Speicherplatz verbraucht. Das Urbild wird nur einmal physikalisch gespeichert, kann aber beliebig oft mit unterschiedlichen Skalierungsangaben in einer Zeichnung verwendet werden, **Bild 3.2.1-7**. Mit der beschriebenen Vorgehensweise können im System TECH2D bis zu 9900 Symbole in direktem Zugriff gehalten werden. Eine Auswahl maschinenbauorientierter Symbole enthält **Bild 3.2.1-8**. Wegen der unbegrenzten Komplexität der Objekte ist die beschriebene Technik auch für Normteile und Wiederholteile verwendbar.

```
 _____     ______          _____        _______
|     |---|      |        |     |------|       |
|_____|   |______|        |_____|      |_______|
```

**Bild 3.2.1-8:** Beispiele für maschinenbauorientierte Symbole

[Photo: Maschinenbauorientierte Symbole]

Scanned by Jonny Oddene for Sintran Data © 2024

48

---

## Page 59

# Zeichnungserstellung und geometrisches Modellieren

Eine weitere rationelle Gestaltungsmöglichkeit besteht durch die Gruppenbildung. Geometrische Elemente können damit zu Bauteilen oder Bauteile zu Baugruppen zusammengefaßt werden. Mit dieser Methode kann der Eingabeaufwand für wiederkehrende Aufgaben innerhalb einer Zeichnung wesentlich verringert werden. Die im Beispiel für eine hierarchische Gruppe dargestellte Schraubverbindung wird erst nach dem Zusammenfügen mit der Mittellinie versehen, da sonst eine Überlappung von Linien zur Verdeckung der kennzeichnenden Zwischenräume bei strichpunktierten Linien führen könnte, Bild 3.2.1-9.

```
   ________        ________
  |        |      |        |
  | Gruppe |      | Gruppe |
  |   A    |      |   G    |
  |________|      |________|
      ||             ||
      ||             ||
   ________        ________
  |        |      |        |
  | Gruppe |      | Gruppe |
  |   B    |      |   G    |
  |________|      |________|
      ||             ||
      ||             ||
   ________        ________
  |        |      |        |
  | Gruppe |      | Gruppe |
  |   C    |      |   G    |
  |________|      |________|
      ||             ||
      ||             ||
   ________        ________
  |        |      |        |
  | Mittellinie   | Mittellinie
  |________|      |________|
```

**Bild 3.2.1-9:** Anwendungsbeispiel für eine Gruppe, erstellt mit TECH2D

---

## Page 60

# Zeichnungserstellung und geometrisches Modellieren

Zur Einbindung von Anwenderprogrammen, entsprechend den Anforderungen bei der praktischen Nutzung des Systems, ist eine sogenannte FORTRAN-Schnittstelle vorgesehen [18]. Hiermit können FORTRAN-Programme als Erweiterung des Grundsystems in den Ablauf der Systemsteuerung eingebunden werden. Die FORTRAN-Schnittstelle besteht aus Verteiler-Programmen, die den Anwendern als Quellcode zur Verfügung stehen und die Möglichkeit bieten, neue Programmaufrufe in das System einzufügen. Die Verteilerprogramme werden durch Bedienerkommandos aktiviert. Anwendungsspezifische Dialoge können dabei sowohl in die Verteilerprogramme als auch in die Anwenderprogramme eingefügt werden, Bild 3.2.1-10. Neben dem Sprachumfang von FORTRAN steht eine Funktionsbibliothek zur Verfügung, die folgende Bereiche abdeckt:

- geometrische Berechnungen,
- Erzeugung geometrischer Elemente,
- Zugriff auf abgespeicherte Elemente über Suchkriterien wie Elementtyp, Lagekoordinaten, Elementnummer,
- Erzeugung von Gruppen und Schichten,
- Verwendung von Zeichnungselementen wie Bemaßung, Schraffur, Text,
- Kopieren von Objekten wie Linien, Gruppen, Zeichnungen,
- Verwendung von Standarddialogen zur Wert-, Punkt- oder Schrifteingabe.

Damit stehen über die FORTRAN-Schnittstelle nahezu alle interaktiv aufrufbaren Funktionen des Systems TECH2D zur Verfügung.

---

## Page 61

# Zeichnungserstellung und geometrisches Modellieren

Ein Anwendungsprogramm zum Zeichnen eines gleichseitigen Dreiecks kann zum Beispiel die folgenden Anweisungen enthalten:

## SUBROUTINE AB1

```
WRITE ( ) 'GLEICHSCHENKLIGES DREIECK'
WRITE ( ) 'FUSSPUNKT DER HOEHE'
CALL BDPUEI (X1, Y1, NR1, ITYP, NF)
WRITE ( ) 'ENDPUNKT DER HOEHE'
CALL BDPUEI (X2, Y2, NR2, ITYP, NF)
.
C HOEHE ZEICHNEN
CALL BLGPP (X1, Y1, X2, Y2, NR3, NF)
```

```ascii
      NR2 = (X2, Y2)
         •
        / \
       /   \
      /     \
     /       \
    /_________\
NR1 = (X1, Y1)

         NR3
```

Dabei bedeuten die zwei benutzten Funktionen aus der Bibliothek:

- **BDPUEI**: Dialogfunktion zur Punkteingabe
  - **Parameter**: nur Ausgabe
  - **X1, Y1** = Punktkoordinaten
  - **NR1** = Elementnummer des Bezugselements
  - **ITYP** = Typ des Elements
  - **NF** = Steuervariable beziehungsweise Fehlernummer

Diese Funktion fordert den Bediener auf, einen Punkt einzugeben oder einen Punkt eines Bezugselements zu identifizieren. Im zweiten Fall wird die Nummer und der Typ des Bezugselements zurückgegeben.

---

## Page 62

# Zeichnungserstellung und geometrisches Modellieren

- **BLGPP:** Gerade Punkt-Punkt  
  **Parameter:** Eingabe  
  X1, Y1 = Startpunkt  
  X2, Y2 = Endpunkt  
  **Parameter:** Ausgabe  
  NR3 = Elementnummer  
  NF = Steuervariable beziehungsweise Fehlernummer  

Diese Funktion erzeugt eine Strecke vom Startpunkt zum Endpunkt. Mit Hilfe der Elementnummer kann diese Strecke manipuliert werden, zum Beispiel Drehen, Verschieben, Duplizieren.

```mermaid
graph TD
    A[Interaktion] --> B[FORTRAN Schnittstelle]
    B --> C[Anwendungsprogramme]
    A --> D[Geometriemodellierfunktionen]
    D --> E[Objektdaten]
    C --> F[FORTRAN I/O]
    F --> G[externe Daten]
```

*Bild 3.2.1-10: Nutzung der FORTRAN-Schnittstelle im System TECH2D*

*Bild 3.2.1-11 enthält ein Praxisbeispiel einer technischen Zeichnung, das mit Hilfe einer Reihe der zuvor beschriebenen Funktionen realisiert wurde.*

---

## Page 63

# Zeichnungserstellung und geometrisches Modellieren

![Technische Zeichnung und Schnittdarstellung von Komponenten]

[ASCII Art of the drawing]

```
 ________________
|                |
|    ________    |
|   |        |   |
|   |  Gear  |   |
|   |________|   |
|                |
|________________|

     _
  --| |--
    | |   <-- Cross-section view
    | |

```

**Bild 3.2.1-11:** Praxisbeispiel einer technischen Zeichnung, erstellt mit TECH2D

[Details of the table in the upper right corner]

| Feld      | Wert            |
|-----------|-----------------|
| Name      | [illegible]     |
| Datum     | [illegible]     |
| Geprüft   | [illegible]     |
| Norm      | [illegible]     |
| Maßeinheit| [illegible]     |

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 64

# Zeichnungserstellung und geometrisches Modellieren

Eine räumliche Darstellung ist für eine Reihe von Aufgaben auch dort wünschenswert, bei denen im wesentlichen zweidimensional gearbeitet werden kann. Mit einer Systemfunktion zur isometrischen Darstellung kann ohne ein dreidimensionales Modell der Eindruck einer räumlichen Anordnung vermittelt werden. Für die Herstellung von Ersatzteilkatalogen, Bedienungsdokumentationen und ähnlichen Aufgaben kann diese Vorgehensweise ausreichend sein. Es können prismatische Körper und in vereinfachter Form auch rotationssymmetrische Körper verarbeitet werden. Zur Nutzung der Funktion ist es erforderlich, den Körper in seiner Vorderansicht und Seitenansicht sowie gegebenenfalls auch Draufsicht und Rückansicht darzustellen. In der Vorderansicht muß eine waagerechte Mittellinie definiert werden. Bei der Festlegung der Lage der isometrischen Darstellung wird zunächst die Mittellinie und der Bezugspunkt der Vorderansicht übernommen, *Bild 3.2.1-12a*.

```
  Seitenansicht       Vorderansicht

  +-------+           +-------+
  |       |           |       |
  |   *   |           |       |
  | A3    |           |       |
  +-------+           |   A1  |
      |               *-------*
      |                   |
  +---+---+           +---+---+
  |       |           |       |
  +-------+           +-------+

         \
          \ A2
```

*Bild 3.2.1-12a*

---

## Page 65

# Zeichnungserstellung und geometrisches Modellieren

Sodann werden die einzelnen Elemente in die isometrische Darstellung übertragen, Bild 3.2.1-12b.

## Seitenansicht

```plaintext
         A7
          x
          |
   A6     |
    x     |   A13
     \    |    x
     A5\  |  /A14
 ____x__\|/_
|   A3   x  | A9
|    x->x   |
|_____/_____| A10
      x  A12
     A15
      |
      |
      x
     A11
```

## Vorderansicht

```plaintext
    ____
   | A1 |
   |____|
       
      x
     A1'
     x
     | 
    x    x A16
  A4     |
    \____|
      A17
```

## Isometrische Darstellung

```plaintext
   ____
  /A2 /|
 /___/ |
|____|/
```

Bild 3.2.1-12b

---

## Page 66

# Zeichnungserstellung und geometrisches Modellieren

Die Vervollständigung des isometrischen Bildes und das Ausblenden verdeckter Kanten erfolgt interaktiv, Bild 3.2.1-12c.

## Seitenansicht

```
     +-------+
     |       |
 O---+       +---O
     |       |
     +-------+
```

## Vorderansicht

```
       A42      A41
        |       |
    +---+---+   |
    | A44 A43|  A39
    +---+---+   |
    |   | A40|  A38
    +---+---+---+
    |   A1   | A1'
```

## Draufsicht

```
 +------------------+
 |                  |
 O------------------O
 |                  |
 O------------------O
```

## Isometrische Ansicht

```
                                          
      +--------+         
     /        /|        
    +--------+ |        
    |        | +        
    |        |/         
    +--------+
       A2
```

*Bild 3.2.1-12c*

---

## Page 67

# Zeichnungserstellung und geometrisches Modellieren

## 3.2.2 Dreidimensionale Geometrieverarbeitung

Bei der überwiegenden Anzahl der volumenorientierten 3D-CAD-Systeme, die nach dem Generierungsprinzip arbeiten, werden die Bauteile sequentiell aus Verknüpfungen von Bauelementen beschrieben. Diese Beschreibungsmethode erfordert die gedankliche Zerlegung des darzustellenden Bauteils in die vom jeweiligen System verarbeitbaren Grundvolumenelemente. Diese Grundvolumenelemente müssen entsprechend der Bauteilgeometrie im Raum positioniert, dimensioniert und miteinander verknüpft werden. Ein Beispiel für die Zerlegung eines Bauteils in Grundvolumenelemente zeigt Bild 3.2.2-1. Die Auswahl, Dimensionierung, räumliche Anordnung und Verknüpfung der Grundvolumenelemente wird üblicherweise mittels Menütechnik angesprochen.

```
  _________
 |         |
 | Bohbung |
 |_________|

       
       _____
      |     |
      | Nabe|
      |_____|

  _________
 |         |
 |   Steg  |
 |_________|


   ________
  |        |
  | Grund- |
  | platte |
  |________|
         
    ____
   |    |   
   |____|
   Schraubenlöcher

```

Bild 3.2.2-1: Grundvolumenelemente von Bauteilen [12]

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 68

# Zeichnungserstellung und geometrisches Modellieren

Die Verwendung von Grundvolumenelementen, auch Primitives genannt, minimiert den Beschreibungsaufwand, da keine einzelnen Konturen oder Flächen beschrieben werden müssen, sondern mit einer einzigen Anweisung sofort ein vollständiges Volumen definiert ist. Die Grundvolumenelemente des Systems TECHNOVISION sind in Bild 3.2.2-2 dargestellt. Es sind dies: Quader, Zylinder, Kegelstumpf, Tetraeder, Kugel, Torus und Torusbogen.

```
   _______                     _______          _________
  /      /|                   /       /|       /        /|
 /______/ |         ______   /_______/ |      /________/ |
|      |  |       /      /| |       |  |     |        |  |
|      | /       /______|/  |_______| /      |________| /
|______/         |_____       KUGEL      TORUS    TORUSB
    QUADER      ZYLINDER     KEGELSTUMPF
```

**Bild 3.2.2-2:** Grundvolumenelemente des Systems TECH3D

Die Möglichkeit der zweidimensionalen Beschreibung kann dazu verwendet werden, Profile und Rotationskörper zu generieren. Profile entstehen durch Translation einer geschlossenen Kontur entlang einer geraden Leitlinie. Rotationskörper werden durch Vorgabe einer kreisförmigen Leitlinie erzeugt. Ausgehend von dem gleichen Konturzug können damit unterschiedliche Körper generiert werden. Durch Vorgabe von zwei geometrisch ähnlichen Konturzügen können auch verfremdete Profilkörper entstehen, **Bild 3.2.2-3**.

An einem einfachen Beispiel wird der Eingabeprozeß für das System TECHNOVISION erläutert. Ausgehend von einer Gliederung der Arbeitsfläche des Bildschirms in drei Normalansichtsbereiche und eine Fläche für axonometrische Ansichten kann in einer Normalansicht der Konturzug für die Generierung eines Rotationskörpers eingegeben werden. Die in einer Ansicht durchgeführten Operationen können jeweils in den anderen Ansichten mitverfolgt werden, weil eine gemeinsame rechnerinterne Darstellung zugrunde liegt.

---

## Page 69

# Zeichnungserstellung und geometrisches Modellieren

```
+---------------+           +-------------+
|               |           |             |
|               |---------> |             |
|               |           |             |
|               |           |             |
+---------------+           +-------------+
    ROTATIONSKÖRPER            PROFILKÖRPER

     PYRAMIDE
```

**Bild 3.2.2-3: Profilkörpergenerierung in TECH3D**

So werden nachfolgend die Nut und die gewünschten Bohrungen erzeugt, Bild 3.2.2-4. Die Verknüpfung der einzelnen Grundkörper geschieht durch die mengentheoretischen Operationen Vereinigung, Differenz und Durchschnitt. In geometrischen Modellierern sind für diese Operationen zwei unterschiedliche Methoden entwickelt worden, die Kontaktflächenverknüpfung und durchdringungsmäßige Verknüpfung. Es ist möglich, die Aufgaben der Kontaktflächenverknüpfung auch mittels Durchdringungsalgorithmen zu bearbeiten. Andererseits kann es vorteilhaft sein, beide Algorithmen verfügbar zu haben. Daher kann ein Überwachungsbaustein verwendet werden, der entscheidet, welcher Modul zur Anwendung kommt. Dadurch wird der Anwender entlastet.

Das Verfahren der Kontaktflächenverknüpfung basiert auf der Verwendung von Kontaktflächenpaaren. Dabei werden Flächen, die Kontaktzonen bilden, modifiziert oder teilweise gelöscht. Vorteil des Verfahrens ist, daß aufgrund der Einschränkungen sehr schnell ablaufende 3D-Verknüpfungsalgorithmen zur Verfügung stehen. Die Verknüpfungen der Einzelelemente in Bild 3.2.2-5 zu einem Gesamtbauteil ist ausschließlich mit der Kontaktflächenverknüpfung möglich. Nachteile sind im beschränkten Anwendungsbereich zu sehen sowie in der Tatsache, daß die zu verknüpfenden Flächen vom Benutzer exakt positioniert werden müssen.

---

## Page 70

# Zeichnungserstellung und geometrisches Modellieren

|   |   | B |   |   |
|---|---|---|---|---|
| ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) |
| LS | RL | LS | RL |   |
|   |   |   |   |   |
| ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) |
| VA | DA | VA | DA |   |

|   |   | A |   |   |
|---|---|---|---|---|
| ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) |
| LS | RL | LS | RL |   |
|   |   |   |   |   |
| ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) | ![Diagram](plaintext://) |
| VA | DA | VA | DA |   |

Bild 3.2.4: Interaktive Eingabe von Volumen mit dem System TECH3D

---

## Page 71

# Zeichnungserstellung und geometrisches Modellieren

![3D Diagram](diagram.jpg)

**Bild 3.2.2-5**: Beispiel von Kontaktflächenverknüpfungen

Ein Großteil praxisgerechter Formen läßt sich nur auf der Basis allgemeiner Volumenelementdurchdringungen erfassen. **Bild 3.2.2-6** zeigt die grundsätzlichen Verknüpfungsmöglichkeiten (Vereinigung, Differenz, Durchschnitt) zwischen einem Kegelstumpf und einem Zylinder.

```ascii
     V1            V1 ∪ V2
   __               _____
  /  \             /     \
 /____\___________/_______\
 \    /           \       /
  \__/             \_____/

  V2 \ V1            V1 ∩ V2
 __                  _____
/  \                /     \
\__/                \_____/
```

**Bild 3.2.2-6**: Beispiel für Durchdringungsschritte

---

## Page 72

# Zeichnungserstellung und geometrisches Modellieren

An einem einfachen Beispiel wird der Ablauf des Durchdringungsalgorithmus erläutert, **Bild 3.2.2-7**. Die Elemente Quader und Zylinder sollen vereinigt werden. Dazu werden zunächst die potentiellen Durchdringungsflächen bestimmt. In der endlich berandeten, ebenen Fläche F1 wird eine Ebene aufgespannt. Da die Ebene F1 mit der berandeten Zylindermantelfläche F2 einen Schnitt bilden kann, entsteht ein potentielles Durchdringungsflächenpaar. Sind alle Durchdringungsflächenpaare bestimmt, werden die Durchdringungskurven berechnet. Nachfolgend werden sie so aktualisiert, daß nur die zu jeweils zwei Flächen gehörenden Stücke der Durchdringungskurven übrigbleiben. Danach werden alle Flächenteile gelöscht, die nicht zum verbundenen Volumen gehören.

```mermaid
flowchart TD
    A[VOLUMEN-\nELEMENTE\nDEFINIEREN] --> B[POTENTIELLE\nDURCHDRINGUNGS-\nFLÄCHEN\nERMITTELN]
    B --> C[DURCHDRINGUNGS-\nKURVE\nBERECHNEN UND\nAKTUALISIEREN]
    C --> D[FLÄCHEN\nAUFTEILEN]
    D --> E[FLÄCHEN\nLÖSCHEN]
    A -- V1 --> M1
    A -- V2 --> M1
    B -- F1 --> M2
    B -- F2 --> M2
    C --> M3
    D --> M4
    E --> M5
```

_Bild 3.2.2-7: Darstellung des Durchdringungsalgorithmus_

62

---

## Page 73

# Zeichnungserstellung und geometrisches Modellieren

Die geometrischen und topologischen Daten, die während der Generierung und Verknüpfung der Einzelemente benötigt werden, sind in einer Datenbasis abgelegt. Nach Abschluß der Bauteilgenerierung enthält die Datenbasis alle Daten, die das Bauteil beschreiben. Der Informationsinhalt der Datenbasis hängt dabei von der Leistungsfähigkeit der geometrieverarbeitenden ModuIn ab. Als Beispiel für den Aufbau einer volumenorientierten Datenbasis wird im folgenden die rechnerinterne Darstellung des TECH3D-Systems beschrieben. Das Datenverwaltungssystem der rechnerinternen Darstellung ermöglicht eine Reihe von unterschiedlichen Organisationsformen der Daten. Eine Ausprägung ist die folgende: Die Datenbasis ist hierarchisch in fünf Klassen eingeteilt. Dabei repräsentiert die Klasse 5 Baugruppen, die Klasse 4 Volumina, die Klasse 3 Flächen, die Klasse 2 Konturelemente und die Klasse 1 Punkte. Die logischen Verbindungen der Elemente in den verschiedenen Klassen und innerhalb einer Klasse werden durch Relationen dargestellt.

Die verwendete Netzwerkstruktur ermöglicht, ausgehend von einer Baugruppe, die zugehörigen Volumenelemente, die zu jedem Volumen zugehörigen Flächen, die Ränder der einzelnen Flächen in Form von Konturelementen sowie deren Anfangs- und Endpunkte abzuspeichern und in Beziehung zueinander zu setzen.

Neben den geometrischen Daten, wie den Koordinaten der Punkte oder den Flächennormalvektoren, können den Elementen mikrogeometrische Daten zugeordnet werden. Mikrogeometrische Daten sind beispielsweise Passungstoleranzen, Oberflächengüten oder Härtungsbereiche \[15\].

Der Zugriff auf Elemente, Daten und Relationen in der Datenbasis erfolgt über eine standardisierte Schnittstelle. Damit ist es möglich, Elemente, Daten und Relationen zu erzeugen, zu ändern und zu lesen \[6,16\].

Die ausgehend von der Bauteildefinition erstellten rechnerinternen Darstellungen stellen die Datenbasis für alle folgenden rechnerunterstützten Prozesse dar. Diese Prozesse reichen von der Erzeugung perspektivischer Darstellungen bis hin zur Bereitstellung von Informationen für Arbeitsplanungsprozesse.

[Photo: Scanned by Jonny Oddene for Sintran Data © 2024]

---

## Page 74

# Zeichnungserstellung und geometrisches Modellieren

Die grafische Darstellung räumlicher Bauteile erfordert zur Vermittlung eines anschaulichen und eindeutigen Bildes drei Arbeitsschritte:

- Transformation des Bauteils in die gewünschte Raumlage,
- Erzeugen von Sichtkanten an gewölbten Flächen und
- das automatische Ausblenden verdeckter Kanten.

Die Arbeitsschritte zwei und drei können nur durchgeführt werden, wenn eine flächen- oder volumenorientierte Bauteildarstellung vorliegt. Das bedeutet, daß eine eindeutige grafische Darstellung von Bauteilen nur mit flächen- oder volumenorientierten CAD/CAM-Systemen möglich ist. Beispielsweise werden bei der Sichtkantenberechnung für Zylinder die Sichtgeraden abhängig vom Projektionswinkel berechnet. Danach erfolgt die Schnittpunktberechnung zwischen Sichtgeraden und den Konturelementen der gewölbten Fläche. Der nächste Schritt besteht im Segmentieren der Konturelemente an den Schnittpunkten und Generieren der Sichtkanten. Im letzten Schritt werden aus den Sichtkanten und aus einem Teil der Konturelemente die sichtbaren Teillflächen der gewölbten Fläche festgelegt. Ein Beispiel für das Berechnen von Sichtkanten an einem rotationssymmetrischen Bauteil ist in Bild 3.2.2-8 dargestellt.

```
  ________________
 /                \
|                  |
|  _____________   |
| /             \  |
| |   _______    | |
| |  |       |   | |
|  \ |       |  /  |
|   \|_______|_/   |
|                  |
|                  |
 \________________/
```

**Bild 3.2.2-8**: Sichtkantengenerierung

---

## Page 75

# Zeichnungserstellung und geometrisches Modellieren

**Bild 3.2.2-9** enthält eine als Volumenmodell rechnerintern aufgebaute Getriebebaugruppe. Im Bild sind einmal alle Konturelemente in Form eines Drahtmodells ausgegeben worden. Der andere Bildteil enthält die Baugruppe nach dem Ausblenden der verdeckten Kanten. Bei Anwendung von Farbrastergeräten kann die Visualisierung mit farbschattierten Darstellungen fotografieähnlich gestaltet werden. In **Bild 3.2.2-10** ist die zuvor gezeigte Baugruppe als Explosionsdarstellung farbschattiert dargestellt. Im Gegensatz zu der aus zweidimensionalen Modellen hergeleiteten isometrischen Darstellung können hier beliebige Raumlagen gewählt werden, und es ist nicht erforderlich, die Konturen der Elemente zur Ausgabe interaktiv zu manipulieren. Nach dem Festlegen der Raumlage aller Bauteile läuft der Visualisierungsvorgang automatisch ab.

```
           _____
          /     \
         /       \
        /         \
       /           \
      /             \
   __/               \__
  |                     |
  |                     |
  |                     |
  |____             ____|
       \___________/
```

*Bild 3.2.2-9: Ausblenden verdeckter Kanten*

Ein weiteres Beispiel, das unter Anwendung der gleichen Vorgehensweise erzeugt wurde, ist ein Schmiedewerkzeug. Es wird mit drei Ansichten und einer räumlichen Darstellung als Endergebnis gezeigt. Zusätzlich ist die Explosionsdarstellung als Schnittbild abgebildet, **Bild 3.2.2-11**. Volumenorientierte Modellier-Systeme verfügen über Algorithmen, die es ermöglichen, ausgehend von der Definition der Schnittebene die Schnittfläche automatisch zu ermitteln. Anschließend erfolgt ein Aufteilen des Bauteils an der Schnittfläche und ein Löschen der nicht benötigten Bauteilhälfte. Abgesetzte Schnitte werden mittels Durchdringungsalgorithmen hergestellt.

---

## Page 76

# Zeichnungserstellung und geometrisches Modellieren

![Photo: Farblich schattierte Explosionsdarstellung von technischen Komponenten](attachment)

*Bild 3.2.2-10: Farblich schattierte Explosionsdarstellung, erzeugt mit TECH3D.*

Die Vorteile der kombinierten Anwendung von geometrischen Modellierfunktionen können am Beispiel einer dreidimensionalen Änderungskonstruktion gezeigt werden. Bei der Veränderung eines Kupplungsteils wird zunächst der Flanschdurchmesser geändert und die Bohrung achtmal durchgeführt. Danach werden Welle, Pingen und Stirnnut verschoben, die Paßfedernut verlängert. Nach dem Duplizieren der Paßfedernut und Verbreiterung der Stirnnut wird die Stirnnut in eine Schwalbenschwanznut verändert, die überflüssige Paßfedernut wird gelöscht und der Flansch mit Fasen versehen, *Bild 3.2.2-12*.

---

## Page 77

# Zeichnungserstellung und geometrisches Modellieren

```
    ___________               ___________
   |           |             |           |
   |   _____   |             |   _____   |
   |  |     |  |             |  |     |  |
   |  |     |  |             |  |     |  |
   |  |_____|  |             |  |_____|  |
   |___________|             |___________|

   ___________               ___________
  |           |             |            |
  |   _____   |             |   ______   |
  |  |     |  |             |  |      |  |
  |  |     |  |             |  |______|  |
  |  |_____|  |             |            |
  |___________|             |____________|

   ___________               ___________
  |           |             |            |
  |  _______  |             |  ________  |
  | |       | |             | |        | |
  | |_______| |             | |________| |
  |___________|             |____________|
```

_Bild 3.2.2-11: Schnittbildung einer Explosionsdarstellung, erzeugt mit TECH3D_

---

## Page 78

# Zeichnungserstellung und geometrisches Modellieren

```
[Diagram of multiple 3D components with circular parts and extensions]

   1.             2.           3. 

[components]  [components]  [components]
 
   4.             5.
  
[components]  [components]
```

**Bild 3.2.2-12: Änderung von Bauteilen, gezeigt mittels TECH3D.**

Die Anwendung des dreidimensionalen Modells als Basis für die Herstellung technischer Zeichnungen demonstriert Bild 3.2.2-13 mit einem Seitenlager. Es wird bereits bei diesem relativ einfachen Bauteil gezeigt, daß sich die technische Zeichnung durch zusätzliches Vorhandensein der räumlichen Darstellung mit strichlierten ausgebblendeten Kanten leichter interpretieren läßt.

---

## Page 79

# Zeichnungserstellung und geometrisches Modellieren

Wie bei der Herstellung technischer Zeichnungen kann die Makrotechnik auch bei dreidimensionaler Geometrieverarbeitung zu einer Reduzierung des Eingabeaufwandes angewendet werden. Aufgrund der höheren Komplexität dreidimensionaler geometrischer Prozesse sind auch die Anforderungen an Eingabe und Verarbeitung dreidimensionaler dimensions- und gestaltvariabler Makros höher. 3D-Makros sind prozedural aufgebaut, wodurch festgelegt ist, daß nicht die endgültige Gestalt, sondern die Vorschriften zu ihrer Bildung abgelegt werden [46]. Weil die Variationsregeln durch eine Folge von Änderungsfunktionen und ihren Verknüpfungen zu den betroffenen geometrischen Elementen festgelegt werden, müssen die formalen Parameter der Makros in Zusammenhang mit den Änderungsfunktionen gebracht werden.

Eine wichtige Parameterbereitstellung erfolgt über Berechnungen. Mit Verfahren der polnischen oder Postfix-Notation können komplexe arithmetische Berechnungen durch eine Folge von Operanden und Operatoren abgebildet werden. Im Makroverarbeitungsmodul des COMPAC-Systems sind Möglichkeiten zur Abspeicherung von Berechnungsvorschriften vorgesehen, so daß Normteilbeschreibungen, Variantenkonstruktionen und Baueinheitenentwicklungen durchführbar sind. Die Komplexität geforderter Bauteildarstellungen führt zur Schachtelung von Makros. Dies bedeutet, daß sich Makros aus anderen zusammensetzen und keine Begrenzung der Schachtelungstiefe vorliegt. Ein mit COMPAC erzeugtes Beispiel geschachtelter Makros ist Bild 3.2.2-14 zu entnehmen.

Für die Beschreibung von Freiformflächen ist eine Reihe mathematischer Methoden entwickelt worden. So werden beispielsweise bei der Methode nach Coons sogenannte Twistvektoren vorgegeben, die Steigungsbedingungen der Flächenränder festlegen. Spline-Flächen werden durch Punkte definiert.

Neben den Bézier-Kurven- und -Flächendarstellungen ist besonders das B-Spline-Verfahren für die Anwendung in geometrischem Modellieren geeignet. B-Splines ermöglichen das lokal beschränkte Modellieren einer Fläche ohne Auswirkungen auf andere Flächenbereiche. Damit sind Flächenmanipulationsformen realisierbar, die im Design und bei der Konstruktion von Flächenmodellen vorteilhaft angewendet werden können.

---

## Page 80

# Zeichnungserstellung und geometrisches Modellieren

```
 _______________________________
|          |          |        |
|          |          |        |
|          |          |        |
|__________|__________|________|
|          |          |        |
|          |          |        |
|          |          |        |
|          |          |        |
|__________|__________|________|
```

Bild 3.2.2.13: Herstellung von Werkstattzeichnungen aus 3D-Bauteilbeschreibungen, gezeigt mit TECH3D und TECH2D

[Scanned by Jonny Oddene for Sintran Data © 2024]

---

## Page 81

# Zeichnungserstellung und geometrisches Modellieren

```
   +--------+        +--------+        +-----+
  /        /|       /        /|       /     /|
 +--------+ |      +--------+ |      +-----+ |
 |        | +      |        | +      |     | +
 |        |/       |        |/       |     |/
 +--------+        +--------+        +-----+

                 <--------        <--------

  +--------+        +--------+
 /        /|       /        /|
+--------+ |      +--------+ |
|        | +      |        | +
|        |/       |        |/
+--------+        +--------+
```

_Bild 3.2.2-14: Beispiel für die Anwendung geschachtelter 3D-Makros mit COMPAC [45]._

Die Verwendung von B-Spline-Flächen ermöglicht eine große Anwendungsbreite [13]. Häufig werden Freiformflächen von reinen Flächenmodellen verarbeitet. Dabei können beispielsweise Profflächen durch Bewegung einer Stützkurve entlang einer Leitlinie oder Rotationsflächen durch Drehung einer Kontur um eine Achse erzeugt werden. Unter Lofting versteht man das punktweise Verbinden mehrerer Spline-Konturen miteinander. Die Spline-Konturen stellen Schnitte durch die erzeugte Fläche dar, _Bild 3.2.2-15_.

---

## Page 82

# Zeichnungserstellung und geometrisches Modellieren

| PROFILFLÄCHE | LOFTINGFLÄCHE | ROTATIONSFLÄCHE |
|--------------|---------------|-----------------|
| ![Oval shapes merged by line] | ![Two ovals connected] | ![Oval above circle] |
| ![Cylindrical grid structure] | ![Curved grid structure] | ![Bent grid shape] |
| ![Complex grid curve] | | |

**Bild 3.2.2-15:** Manipulationsmöglichkeiten mit B-Spline-Kurven und -Flächen, erzeugt mit TECHSURF

Erstrebenswert ist die Integration von Freiformflächen in einen Volumenmodellierer. Hierzu muß sowohl eine Verknüpfung der Objektdaten als auch der Verarbeitungsalgorithmen zwischen den analytisch beschreibbaren Flächen und den Freiformflächen durchgeführt werden. Bild 3.2.2-16 stellt die

[Photo: Scanned by Jonny Oddene for Sintran Data © 2024]

---

## Page 83

# Zeichnungserstellung und geometrisches Modellieren

Architektur eines Systems dar, das sowohl analytische Flächen wie Freiformflächeninformationen im Volumenmodell verarbeiten kann. Die Verwendung von Freiformflächen als Berandung von Volumen wird durch eine Integration der Informationsstrukturen erreicht. Ein Beispiel zeigt Bild 3.2.2-17.

## Systembild Geometrie-Erstellung in TECHNOVISION

```mermaid
flowchart TD
    A[Geometrie-Eingabe]
    A -->|interaktive Definition| B
    A -->|Makro-Verarbeitung| C
    B --> D[FORTRAN-Schnittstelle]
    C --> D
    D --> E[Volumenmodell]
    E -->|analytische Flächen| F
    E -->|Freiformflächen| G
    F --> H[Schnittstelle zur rechnerinternen Darstellung]
    G --> H
    H --> I[(Objektdaten)]
    J[Benutzer-Schnittstelle] --> K[Anwendungen]
    K --> D
```

*Bild 3.2.2-16: APS-Systemarchitektur zur Verknüpfung von analytisch beschreibbarer Geometrie mit B-Splines [13]*

---

## Page 84

# Zeichnungserstellung und geometrisches Modellieren

[Photo: 3D model of a metallic component]

_3.2.2-17: Anwendungsstudie des APS-Geometric-Modellers [17]_

---

Scanned by Jonny Oddene for Sintran Data © 2024

74

---

## Page 85

# Anwendungssysteme

## 4.1 Konstruktionsorientierte Anwendungen

### 4.1.1 Allgemeines

Anwendungsmoduln auf der Basis von leistungsfähigen Grundsystemen sind eine wesentliche Voraussetzung für den wirtschaftlichen Erfolg der CAD/CAM-Technologie. Als Anwendungsmoduln sind alle Softwarepakete anzusehen, die sich der Systemschnittstellen von Grundsystemen bedienen. Zu unterscheiden sind Anwendungssysteme, die vom Anbieter des CAD/CAM-Systems geliefert werden, von solchen, die von dritter Seite entwickelt werden und mit dem Grundsystem koppelbar sind, sowie Anwendungssysteme, die vom Anwender selbst oder in seinem Auftrag erstellt werden. Das anwenden de- Unternehme sollte in jedem Fall die Frage der Wartung für das Anwendungssystem klären.

### 4.1.2 Normteile

Die Verwendung von zuvor definierten Geometrien in einem CAD/CAM-System reduziert den Eingabeaufwand und hilft Fehler zu vermeiden. Der Begriff Normteil kann sowohl für Werksnormteile wie für allgemein übliche Standardteile und DIN-Teile verwendet werden. Obwohl die zur Anwendung kommenden Algorithmen und Datenstrukturen auch prinzipiell für Wiederholteile verwendbar sind, wird in diesem Abschnitt nur auf Normteile eingegangen. Normteile können einerseits aus einer Bibliothek abrufbar sein, fehlende Normteile können vom Anwender definiert und für spätere Nutzung in die Bibliothek eingetragen werden. Da die Verarbeitung von Normteildaten auf der Basis von Geometrievarianten realisiert werden muß, bieten sich drei Lösungsmöglichkeiten an:

- Funktionsmakros durch Festlegung von Befehlsprozeduren,
- assoziative Variantentechnik,
- Nutzung einer Compiler-Sprache mit verfügbaren Schnittstellen wie der beschriebenen FORTRAN-Schnittstelle.

Die Anwendung von Compiler-Sprachen bietet bezüglich Dialogführung, Tabellenverarbeitung, Laufzeitverhalten und Funktionsumfang Vorteile. Neben den Möglichkeiten der Variantenbildung sind Tabellenverarbeitungssysteme für

---

[Page Footer: Scanned by Jonny Oddene for Sintran Data © 2024]

---

## Page 86

# Anwendungssysteme

eine umfassende Lösung erforderlich. Wird mit einem zweidimensionalen System, wie in Abschnitt 3.2.1 beschrieben, mit Hilfe eines Eingabetabletts gearbeitet, dann bietet sich an, diese Eingabeform auch für die Auswahl von Normteilen anzuwenden. Sogenannte Tabletaufleger können auf die freie Fläche des Menüfeldes (siehe Bild 3.2.1-2) aufgelegt werden, **Bild 4.1.2-1**. Infolge einer Nummerierung der Aufleger kann eine große Anzahl unterschiedlicher Normteile mit dem System verarbeitet werden. Der Benutzer muß dazu die jeweilige Auflegernummer in das System eingeben. Hat der Benutzer ein Normteil ausgewählt, dann ist die Angabe von Abmessung und Lage erforderlich. Bei einigen Normteilen sind Nenndurchmesser beziehungsweise Nennlängen zur näheren Beschreibung erforderlich. Derartige Daten können bei der Auslegung eines Auflegers mit berücksichtigt werden. Auch die Winkellage kann bereits aufgrund der am häufigsten vorkommenden Fälle in das Auflegerblatt integriert werden. Mit den auch sonst für zweidimensionale Eingaben vorgesehenen Möglichkeiten zur Bestimmung eines Punktes wird die Positionierung des Normteils vorgenommen. Nach dem Einbringen eines Normteils in eine Zeichnung kann damit gearbeitet werden wie mit einer Gruppe. Verschiebungen, Drehungen und Löschungen sind mit den im System ohnehin verfügbaren Funktionen durchführbar.

```
   ┌───┬───┬───┬────┬────┬────┬────┬───┬───┬───┐
   │   │   │   │    │    │    │    │   │   │   │
   │ M │ M │ M │ 45 │ 56 │ QF │ BL │   │   │   │ Freie
   │ 39│ 38│ M │    │    │    │    │91 │   │   │ 
   ├───┼───┼───┼────┼────┼────┼────┼───┼─┬─┼─┬─┤
   │*39│*38│M37│ 39 │ 38 │M32 │ H9 │   │ │ │ │ │
   ├───┴───┴───┴────┴────┴────┴────┴───┼─┼┼─┼─┤
   │ 80 · · · · · · · · · · · · · ·   │90│ │ │ │
   │   │                               │  │ │ │ │
   │   │             TECHNOVISION      │  │ │ │ │
   ├───┴────┬───┬────┬────┬─┬─┬─┬──────┼───┼┼─┼─┤
   │ 70     │   │94  │891 │G │B│B│W   │S94│  │ │ │
   │   ·    │EJ │    │    │ F│L│U│    │    │  │ │ │   L
   ├───┬────┼───┼╨╨╨╨╨╨╨╨╨╨╨╨╨╨╨╨╨╨╨───┼───┼───┤
   │   │ E  │71 │ PN │51  │ B │ L │ 65 │   │   │   °
   │   │    │___│    │    │ R │ F │    │   │   │
   └───┴────┴───┴────┴────┴───┴───┴────┘   │   │ 
```

**Bild 4.1.2-1**: Auswahlmöglichkeit von Normteilen mit Tabletaufleger im System TECHNOVISON

Die Verarbeitung von Normalienkatalogen kann mit den gleichen softwaretechnischen Werkzeugen durchgeführt werden wie die Anwendung von Normteilen.

76

---

## Page 87

# 4.1.3 Blechteile

Die Zunahme von Ur- und Umformtechnik zur Herstellung von Bauteilen hat eine verstärkte Anwendung von Blech als Konstruktionsmittel bewirkt. Rationelle Fertigungsgegebenheiten und die Vorteile des Leichtbaus sind Gründe für diese Entwicklung. Der konstruktive Vorgang sieht im wesentlichen zwei Arbeitsschritte vor, die räumliche Auslegung als einbaubares Geräte- oder Maschinenteil und die fertigungstechnische Aufbereitung in Form einer Abwicklung.

Es sind zur Beschreibung des räumlichen Bauteils unterschiedliche Verfahren entwickelt worden. Die idealisierte Darstellungsform durch Nutzung der neutralen Faser kann mit einer Blechdicke „Null” arbeiten. Weil sich dabei in einem dreidimensionalen Geometrieverarbeitungssystem ausschließlich mit Flächen arbeiten lässt, kann der Verarbeitungsaufwand niedrig gehalten werden. Aufgrund der fehlenden räumlichen Blechstärke können sich jedoch Erscheinungen bei Einbauuntersuchungen ergeben.

Die Verwendung der Eigenschaften von Volumenmodellen bei der Blechteilkonstruktion vermeidet diesen Nachteil. Die Vorgehensweise orientiert sich an den Verknüpfungsmöglichkeiten für Bauteilabschnitte. Einzelne Blechabschnitte werden als Profilkörper generiert und kontaktflächenmäßig verknüpft. Zur Anwendung können ebene, zylindrische und kegelige Segmente kommen. Schief im Raum liegende Blechsegmente können nach der Profilkörpergenerierung durch Drehung in die gewünschte Lage gebracht werden, Bild 4.1.3-1. Nach der Kontaktflächenverknüpfung der einzelnen Blechsegmente liegt das Blechteil in seiner Rohform vor. Mit Hilfe der Manipulationsfunktionen des 3D-Systems lassen sich Bohrungen, Verrundungen und Fasen erzeugen. Bild 4.1.3-2 enthält das Blechteil in farbschattierter Darstellung.

Die Abwicklung des Blechteils erhält man durch einen automatisch ablaufenden Algorithmus. Korrekturen der Biegebereiche können dabei berücksichtigt werden. Mit Hilfe von Funktionen der zweidimensionalen Geometrieverarbeitung wird eine fertigungsgerechte Bemaßung des Blechteils vorgenommen, Bild 4.1.3-3. Vorlagen dieser Art werden zur Flächenschachtelung und zur Werkzeugkonstruktion verwendet.

---

## Page 88

# Anwendungssysteme

```
   ____________________________
  /                            \
 /                            /|
-----------------------------/ |
|  Profilkörper aus Draufsicht |
|  Profilkörper aus Vorderansicht
|  Profilkörper aus Seitenansicht
|  Profilkörper aus Draufsicht 
|  gedreht um X-Achse
```

```
   ______________________
  /_____________________/|
 //                    //|
||  |----------------||| |
||  |                  || |
||  |                  || |
||  |                  || 
 \\ |                 // 
  \\|_________________/
```

_Bild 4.1.3-1: Blechkonstruktion mit Profilen im System TECHNOVISION_

78

---

## Page 89

# Anwendungssysteme

![Photo: Color-shaded sheet metal representation]

**Bild 4.1.3-2**: Farbschattierte Blechteildarstellung mit dem System **TECHNOVISION**

```
 ASCII Diagram of Sheet Metal Representation
 _______________
|               |\
|    _______    | \
|   |       |   |  \
|   |       |   |   \
|   |_______|   |____\
\_______________\
```

**Bild 4.1.3-3**: Automatisch abgewickelte und interaktiv bemasste Blechteildarstellung, erstellt mit **TECHNOVISION**

---

## Page 90

# Anwendungssysteme

## 4.1.4 Entscheidungstabellen

Stücklistengenerierung für Baukasten- und Variantenprodukte sowie automatische Arbeitsplanerstellung erfordern anwendungsorientierte Abläufe, die vom Anwenderbetrieb aufgrund der Abhängigkeit von Organisation und Produkt selbst programmiert werden sollten.

Ablauflogiken dieser Art können in vielen Fällen durch die Verknüpfung von Compiler-Sprachen wie FORTRAN mit einer Entscheidungstabellenverarbeitung hergestellt werden. Entscheidungstabellen sind tabellarische Verbindungen von Bedingungen und Aktionen in Form von „Wenn-dann”-Beziehungen. Um dem Anwender eine leichte Handhabung eines Entscheidungstabellensystems zu ermöglichen, sollten Editier- und Prüfprogramme vorhanden sein. Den Aufbau eines mit einem CAD/CAM-System gekoppelten Entscheidungstabellensystems zeigt Bild 4.1.4-1.

Im Falle des Entscheidungstabellensystems ET-EPOS werden die Entscheidungstabellen entsprechend DIN 66241 aufgebaut und durch die Verknüpfungsformen Folge, Verzweigung, Verschachtelung und Schleife miteinander verbunden. Die Realisierung erfolgt über Sprunganweisungen, die in der Verarbeitung der Unterprogrammtechnik entsprechen. In einer Entscheidungstabelle können arithmetische Operationen und Vergleichsoperationen wie beispielsweise größer, ungleich und kleiner gleich verwendet werden. Logische Operationen werden mit UND sowie ODER gebildet.

---

## Page 91

# Anwendungssysteme

## SYSTEMERSTELLUNG UND -WARTUNG

- Erstellung und Änderung der Entscheidungstabellen
- Konstruktionslogik des Werkstücks in Entscheidungstabellen
- Varianten­auswahl
- Textbausteine Teile­beschreibungen Arbeits­pläne Kalkulations­daten
- Datei­erstellung und ­wartung
- CAD (AM)-System Modell­erzeugung und ­wartung
- Werkstück­modell

## SYSTEMNUTZUNG

- Eingabeprozedur Abruf Steuerung zur Produktionsplanung Entscheidungs­tabellen-Inter­pretations­programm
- Ausgabe­prozedur Zwischen­ergebnisse
- Text­erstellung
- Zeichnungs­erstellung

## Erfassung des Kundenwunsches

- Checkliste
- Katalog
- Produktbeschreibende Parameter

```
    +-----------------+
    |   Checkliste    |
    +-----------------+
        |
        |
    +-----------------+
    |     Katalog     |
    +-----------------+
        |
        |
    +-------------------------------+
    | Produktbeschreibende Parameter|
    +-------------------------------+
        |
```

- Kalkulation
- Arbeits­plan
- Stück­liste
- Angebots­text

```
    +------------------+     +-------------------+
    |  Kalkulation     |     |     Stückliste    |
    +------------------+     +-------------------+
         |                          |
         +--------------------------+
         |
         v
    +-------------------+
    |   Arbeitsplan     |
    +-------------------+
         |
         |
    +-----------------+
    |  Angebots­text  |
    +-----------------+
```

[Photo: Zeichnungs­erstellung Diagram]

*Bild 4.1.4-1: Kopplung eines Entscheidungs­tabellen­systems mit CAD/CAM*

---

## Page 92

# Anwendungssysteme

## 4.1.5 Finite-Elemente-Berechnungen

Der Anteil von Berechnungen im Maschinenbau ist einer steigenden Tendenz unterworfen, weil höhere Anforderungen an die Werkstoffausnutzung gestellt werden. Konstrukteure haben bisher die schwierigeren Berechnungen an Berechnungsingenieure weitergeleitet. Dieser Sachverhalt ist im wesentlichen auch bei Anwendung von CAD/CAM-Systemen erhalten geblieben, obwohl nun eine leichtere Verknüpfung mit Berechnungsverfahren möglich ist. Im Zusammenhang mit CAD/CAM-Systemen sind vor allem Nachrechnungsverfahren zu nennen. Ausgehend von der Auslegung eines Bauteils können mit Hilfe der dazu anwendbaren Finite-Elemente-Methoden Spannungen und Durchbiegungen ermittelt werden. Für die Berechnung nach der Finite-Elemente-Methode wird die Bauteilgeometrie durch eine endliche Anzahl von Elementen angenähert. Es kommen Elemente wie Stäbe, Scheiben, Platten und 3D-Elemente zur Anwendung. Diese Elemente besitzen einen vereinfachten Spannungs- und Formänderungszustand.

Drei Voraussetzungen sind bei der FE-Methode zu berücksichtigen: die angreifenden und inneren Kräfte müssen im Gleichgewicht sein; benachbarte Elemente dürfen nach der Deformation weder auseinanderklaffen noch sich durchdringen und müssen an kinematisch geführten Randpunkten den Randbedingungen entsprechen; die Beziehungen zwischen Spannungen und Dehnungen werden über das Materialgesetz bestimmt. Mit Hilfe des Prinzips der virtuellen Arbeit kann mit einer Kraft- oder Verschiebungsmethode gearbeitet werden. Dabei entstehen Gleichungssysteme mit mehreren hundert oder tausend Unbekannten. Das Lösen der Gleichungssysteme wird durch spezielle FE-Systeme durchgeführt.

Die Bereitstellung der FE-Netze kann durch vom FE-System unabhängige Netzgeneratoren durchgeführt werden oder ein Bestandteil des FE-Systems sein. Entsprechend kann die Ergebnisausstellung unabhängig oder gekoppelt mit dem FE-System sein. Die Netzgenerierung kann weitestgehend automatisch vorgenommen werden, erfordert aber interaktive Eingriffsmöglichkeiten. Netzgenerierung und FE-Berechnung können zwei- und dreidimensional ausgeführt werden. Bei 3D-Netzen sind Flächen- und Volumnetze zu unterscheiden. Bild 4.1.5-1 enthält eine Systemkonfiguration, die auch die Idealisierung der Bau-teilmodelle enthält. Die Idealisierung ist zweckmäßig, weil die Genauigkeit des Berechnungsverfahrens Vereinfachungen zulässt. Eine genaue Nachbildung von Details würde außerdem zu einem erhöhten Aufwand bei der Netzgenerierung und bei der Berechnung führen. Unter Zuhilfenahme der grafisch darstellbaren Ergebnisse können die Bauteile so lange verändert werden, bis sie den Belastungsanforderungen genügen.

---

## Page 93

# Anwendungssysteme

```mermaid
flowchart LR
    A[CAD-MODELL] -->|IDEALISIERUNG| B[TECH2D<br>TECH3D]
    A -->|NETZ-GENERIERUNG<br>MATERIAL<br>RANDBED.<br>LASTFALL| C[PREPROZESSOR]
    C --> D[SCHNITTSTELLE]
    D --> E[FEM-ANALYSE-SYSTEM]
    E --> F[SCHNITTSTELLE]
    F --> G[POSTPROZESSOR]
    G -->|DARSTELLUNG<br>AUSWERTUNG DER<br>ERGEBN.ERGEBN.| H
    B --> A
    I[FEM-MODELL] --> A
    subgraph MODIFIKATION DES CAD-MODELLS
        A
    end
    subgraph MODIFIKATION DES FEM-MODELLS
        I
    end
```

Bild 4.1.5-1: **Konzeption für die Ankopplung von FE-Methoden an ein CAD/CAM-Grundsystem**

## 4.1.6 Schaltplanerstellung

In vielen Maschinenbauunternehmen ist neben den rein maschinenbaulichen Aufgaben infolge der Anwendung von Automatisierungsbausteinen der Bedarf an Stromlauf- und Schaltplänen gewachsen. Die Zielsetzung rechnerunterstützter Stromlauf- und Schaltplanerstellung entspricht denen der Rechneranwendung in Konstruktion und Arbeitsplanung des Maschinenbaus. In kürzerer Zeit sollen bessere Unterlagen erstellt werden. Beispielhaft sind hier Eigenschaften des Systems CADE DDS-C beschrieben.

Mit Hilfe der Makrotechnik kann der Eingabeaufwand reduziert werden. Als Makros können Symbole zusammengefaßt, Teile von Zeichnungsblättern oder vollständige Zeichnungsblätter verarbeitet werden. Symbole werden durch die Angabe logischer, physikalischer und grafischer Beschreibungsmerkmale eindeutig beschrieben. Die als Symbole aufgebauten Schaltzeichen sind in der dafür vorgesehenen Datenbank entsprechend DIN/IEC-Normen abgespeichert. Durch Hinzufügen administrativer Angaben kann man über die Datenbank auch auf Daten der Disposition, Materialbeschaffung und der Lagerhaltung zugreifen, **Bild 4.1.6-1**. Automatische Plausibilitätsprüfungen stellen sicher, daß die erforderlichen Daten vollständig erfaßt werden, daß Verbindungen nicht zu vergessen sind und daß eine falsche Zuordnung von Symbolen vermieden wird.

---

## Page 94

# Anwendungssysteme

Die Eingabe der Daten erfolgt über das Menütablett. Die verwendeten Elemente werden dazu aus der Datenbank aufgerufen. Symbole werden auf dem Bildschirm dargestellt und durch den Anwender positioniert. Querverweise, Klemmvergabe und Kontaktbelegungen werden automatisch durchgeführt, Verbindungen zwischen den Schaltzeichen interaktiv hergestellt. Die so erstellten Potentialnetze werden vom System verwaltet und können sich über eine beliebige Anzahl von Blättern erstrecken. Mit der Auslegung können weitere Funktionen verknüpft werden wie die Überprüfung des Füllgrades von Kabelkanälen und die Berechnung von Leitungsdurchmessern. Durch Verfügbarkeit grafischer Hilfsmittel und 256 Informationsebenen besteht eine hohe Flexibilität bei der Stromlauf- und Schaltplanauslegung. Für das Schaltschranklayout werden die im Stromlaufplan verwendeten Schaltelemente in ihren geometrischen Formen und Abmessungen verfügbar gemacht. Dokumentations- und Produktionsunterlagen werden automatisiert erstellt. Sie enthalten Verbindungslisten, Stücklisten, Referenzlisten, Klemmpläne, Kabellisten, Brückenlisten, Zeichnungen und Verdrahtungslisten.

```
  _________________________________________________________________
 |                                                                 |
 |                                                                 |
 | _______________________________________________________________ |
 ||                                                               ||
 || [ZX91]               QW91                   OL91              ||
 ||  __.____             ____.____             ____.____          ||
 || |  |  |  |          |  |  |  |            |  |  |  |          ||
 || |  |  |  |          |  |  |  |            |  |  |  |          ||
 || |  |  |  |          |  |  |  |----------->|  |  |  |          ||
 || |  |  |  |--------->|  |  |  |            |  |  |  |---------->|
 || |  |  |  |          |  |  |  |  ______    |  |  |  |          ||
 || |  |  |  |          |  |  |  | |      |   |  |  |  |          ||
 || |  |  |  |          |  |  |  | |______|   |  |  |  |          ||
 || |  |  |  |          |  |  |  |            |  |  |  |          ||
 || |__|__|__|          |__|__|__|            |__|__|__|          ||
 ||_______________________________________________________________||
 |_________________________________________________________________|

Bild 4.1.6-1: Interaktiv erzeugter Schaltplan mit DDS-C
```

---

## Page 95

# Anwendungssysteme

In ähnlicher Weise wie bei der Schaltplanerstellung kann, ausgehend von Stromlaufplänen, mit dem System CADES-G ein Leiterplattenlayout vorgenommen werden.

## 4.1.7 Verbindung von Grafik und Text

Textverarbeitung hat seit längerer Zeit die Büroarbeit erleichtert. Textverarbeitung in Verbindung mit grafischer Datenverarbeitung wird in zunehmendem Maße von Ingenieuren einerseits und für administrative Aufgaben andererseits verwendet. Textverarbeitung allein wird vor allem für die Erstellung und Aktualisierung von Berichten, Dokumentationen, Vorschriften, Angeboten, Gebrauchsanweisungen, Montage- und Serviceanleitungen sowie Patentbriefbeschreibungen nutzbar gemacht. Durch eine Kombination mit über die Textverarbeitung hinausgehenden Möglichkeiten wie Geschäftsgraphik, Taschenrechnerfunktionen, Zugriffe auf Datenbanken und die Einbeziehung von 2D- oder 3D-Zeichnungen läßt sich die Anwendungsflexibilität und Benutzerfreundlichkeit steigern.

Es sind Systeme entwickelt worden, die eine gemeinsame Nutzung der Textverarbeitung und grafische Ausgabe eines CAD/CAM-Systems zulassen. Die erzeugbaren Dokumente können mit folgenden Elementen aufgebaut sein:

- Texten,
- numerischen Daten in Tabellen,
- Formularmasken,
- Geschäftsgraphiken wie Balkendiagramme oder Kreissegmentdiagramme,
- Firmenzeichen,
- technische Zeichnungen.

Die Benutzung über ein Terminal und die gemeinsame Ausgabe auf einem Drucker mit grafischer Ausgabemöglichkeit läßt die Dokumentenerstellung in den Arbeitsablauf von Konstrukteuren und Arbeitsplanern integrieren. Dokumentations- und Vertriebsabteilungen können sich erstellter grafischer Informationen leicht bedienen. **Bild 4.1.7-1** enthält als Beispiel ein mit dem System TECHNOTIS erstelltes Dokument.

---

## Page 96

# Anwendungssysteme

Ingenieurbüro Meier & Sohn  
Herrn Dipl.-Ing. Heinz Meier  
Fliederweg 34  

4600 Dortmund 12  
LuRo 29. Januar 1986  

## Angebot zur Konstruktion einer Wellenlagerung

Sehr geehrter Herr Meier,

wir möchten Sie bitten, in Ihrem Angebot vom 14.11.1985 (Wellenlagerung) die an untenstehender Zeichnung erkennbaren Änderungen zu berücksichtigen.

```
    ______
   /      \
  |        |
  | [Gear] |
  |        |
   \______/
      |
    [Shaft]
      |
     //\\
    //  \\
   //    \\
  //      \\  
```

Die Änderungen dieser Konstruktion beschränken sich hauptsächlich auf die Verwendung von Zylinderrollenlagern anstatt der zunächst vorgesehenen Kugellager. Diese Änderung erfolgte, weil durch eine größere Drehzahl als zunächst vorgesehen die Umfangslast beträchtlich größer ist.  
Als zweite Änderung halten wir es für notwendig, die Sicherungsringe aus dem Werkstoff X 12 CrNiMo 18 8 zu fertigen, da wir diese Konstruktion in der Lebensmittelindustrie einsetzen wollen.  
Wir wären Ihnen sehr dankbar, wenn Sie ein neues Angebot mit diesen Änderungen anfertigen würden.

Wir verbleiben

mit freundlichen Grüßen

**LEBENSMITTELWERKE KÖLN GMBH**

*Bild 4.1.7-1: Dokumentenerstellung aus Text und Grafik mit TECHNOTIS*

---

## Page 97

# Anwendungssysteme

## 4.2 Technologische Planung

### 4.2.1 Bedeutung der Geometrie

Die Arbeitsvorbereitung kann in Aufgaben der Arbeitsplanung und den dispositiven Teil der Fertigungssteuerung gegliedert werden. Arbeitsplanung, NC-Programmierung und off-line-Roboterprogrammierung können zu dem Begriff der technologischen Planung zusammengefaßt werden. Sie hat eine enge Beziehung zur Geometrieverarbeitung, weil sie eine Anwendung der Geometrie unter technologischen Randbedingungen darstellt. Die Forderung der Praxis nach einer Wiederannäherung der Aufgabenbereiche von Konstruktion und Fertigung wird aus der Notwendigkeit abgeleitet, bereits während des Konstruktionsprozesses fertigungsorientierte Gestaltungsmaßnahmen durchzuführen.

Rechnerunterstützte Konstruktion und technologische Planung sind teilweise mit gleichen Peripheriegeräten, Rechnern und Programmfunktionen durchführbar. Wird technologische Planung als Simulation der Fertigung und Montage angesehen, dann sind geometrische Werkstückbeschreibungen, Werkzeugbeschreibungen, die Beschreibung von Fertigungs- und Montageeinrichtungen und die grafische Simulation von Fertigungs- und Montageprozessen erforderlich.

Sowohl die grafische Darstellung von Rohteilaktualisierungen wie auch Kollisionsprüfungen bei Werkzeug- und Roboterbewegungen basieren auf geometrischen Beschreibungen. Kopplungs- beziehungsweise Integrationsstufen des geometrischen Modellierens mit Aufgaben der technologischen Planung enthält Bild 4.2.1-1. Die Nutzung geometrieorientierter Systeme ermöglicht eine breite Anwendung grafischer Hilfsmittel, die dem technologischen Planer die Einbringung seines technologischen Know-hows ermöglicht.

### 4.2.2 Rechnerunterstützte Arbeitsplanung

Die Anwendung von Datenverarbeitungsprogrammen zur Unterstützung von Arbeitsplanungsaufgaben ist in einigen Teilbereichen der Arbeitsplanerwaltung und -erstellung schon seit längerer Zeit erfolgreich. Weitergehende Aufgaben, insbesondere im Bereich der Betriebsmittelplanung und Arbeitsablaufplanung, haben sich wegen fehlender Systematik und Algorithmen als schwer automatisierbar erwiesen. Die Einbeziehung neuzeitlicher Informationstechnologien hat die Entwicklung dialogorientierter Arbeitsplanungssysteme ermöglicht, die unter Einbeziehung des menschlichen Erfahrungsträgers eine breite Basis zur Lösung von Arbeitsplanungsaufgaben bilden können, Bild 4.2.2-1. Die Datenbereitstellung für überwiegend geometrie- oder technologisce-

---

## Page 98

# Anwendungssysteme

```mermaid
graph TD
    A[geometrischer Modellierer<br>rechnerinterne<br>Objektdarstellung] --> B(Ausgabe)
    B --> C{Eingabe}
    C --> D[technologische Planung<br>rechnerinterne<br>Objektdarstellung]
    
    E[geometrischer Modellierer<br>rechnerinterne<br>Objektdarstellung] --> F(Ausgabe)
    F --> G{Eingabe}
    G --> H[technologische Planung<br>rechnerinterne<br>Objektdarstellung]

    I[geometrischer Modellierer] --> J[rechnerinterne<br>Objektdarstellung]
    J --> K[technologische Planung]

    L[geometrischer Modellierer] --> M[rechnerinterne<br>Objektdarstellung]
    M --> N[technologische Planung]
```

*Bild 4.2.1-1: Verbindungsmöglichkeiten geometrischer Modellierer mit technologischer Planung [45]*

orientierte Grundprogramme der automatisierten Arbeitsplanungssysteme wird durch Anbindung oder Einbeziehung von Hilfssystemen zur Simulation von Fertigungsprozessen oder zur Entscheidungsunterstützung mit Techniken zur Wissensverarbeitung übernommen. Allgemeine Systeme zur Datenhandhabung und verbesserte Kommunikationstechniken erweitern die Möglichkeiten zur rechnerunterstützten Erstellung der verschiedensten Fertigungsunterlagen.

Die Einbindung grafischer Kommunikations- und Dokumentationsformen stellt hierbei eine wesentliche Erleichterung bei der Aufgabenbearbeitung und Entscheidungsfindung dar. Durch zusätzliche Ausnutzung der visuellen Fähigkeiten des Menschen können die verfügbaren Informationen funktionsorientiert aufbereitet und somit komplexe Zusammenhänge sicherer und schneller vom Benutzer interpretiert werden, *Bild 4.2.2-2*.

---

## Page 99

# Anwendungssysteme

## Informationspotential

```
┌────────────────────────────────────────────────────┐
│                    INFORMATIONSPOTENTIAL            │
├────────────────┬───────────┬────────────┬───────────┤
│ Produkt-        │ Fertigungs- │ Produktions- │ Wirtschaft-  │
│ daten           │ technologien │ systeme       │ liche       │
│                 │             │              │ Kriterien    │
├────────────────┼───────────┼────────────┼───────────┤
│ Interne,        │ Externe    │ Einflüsse    │             │
│                │            │             │             │
└────────────────────────────────────────────────────┘
```

## Arbeitsplanung

```
┌────────────────┐
│ Kommunikation  │
└────────────────┘
        │
        │
        ▼
┌────────────────┐
│  DATEN-        │
│  HANDHABUNG    │
└────────────────┘
```

```
      ▼
┌───────────────────────────┐
│ ARBEITSPLANUNG            │
├───────────────────────────┤
│  VERARBEITUNG             │
│   ┌───────────┐  ┌───────┐ │
│   │ Geometrie │  │ Techno │ │
│   │           │  │ logie  │ │
│   └───────────┘  └───────┘ │
│   │         a            │  │
│   │      ─────          │  │
│   │ sin β = b        │  │
│   │         c          │  │
│   └──────────────────┘  │
│   ┌──────────────────┐  │
│   │   k   = k   1.1 │  │
│   │    s      s      │  │
│   │             h²    │  │
│   ├──────────────────┤  │
│   │   Simulation     │
│   └──────────────────┘
└──────────────────────────────┘
```

## Fertigungsunterlagen

```
┌────────────────┐
│ Arbeits-       │
│ pläne          │
├────────────────┤
│ NC-            │
│ Daten          │
├────────────────┤
│ Prüf-          │
│ daten          │
└───────────────┘
```

[Photo: Diagram of work processes and information flow]

## Bild 4.2.2-1: Informationsverarbeitung der automatisierten Arbeitsplanung [19]

Nach der Definition von AWF/REFA umfaßt die Arbeitsplanung alle einmalig auftretenden Planungsmaßnahmen, wie die fertigungs- und ablaufgerechte Gestaltung der Arbeitsgegenstände und Betriebsmittel, die Festlegung der Arbeitsverfahren, -methoden und -bedingungen sowie die Bereitstellung der Menschen und Betriebsmittel [21].

Die Bedeutung der Arbeitsplanung für das Gesamtunternehmen läßt sich unter anderem daran ermessen, daß durch die Planung annähernd 15 % der Kosten eines Produktes festgelegt werden [22] und die Planungsergebnisse über lange Zeit Gültigkeit besitzen. Sie dienen als Unterlage für weitere Entscheidungen in anderen Abteilungen und beeinflussen somit das Betriebsergebnis. Deshalb sind für die Arbeitsplanung qualitativ hochwertige Hilfsmittel bereitzustellen. Aufgrund des zu berücksichtigenden großen Informationsumfangs können dies nur rechnerunterstützte Systeme sein, die durch Ausnutzung grafischer Möglichkeiten zu aktuellen, fehlerfreien und zuverlässigen Planungsergebnissen beitragen.

Die Fertigungsaufgabe liegt zumeist in Form einer Werkstattzeichnung vor. Sie enthält alle geometrischen, technologischen und organisatorischen Daten.

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 100

# Anwendungssysteme

zur Herstellung des Werkstücks erforderlich sind. Die Werkstücke werden durch den Fertigungsprozeß vom Rohteil oder Halbzeug in einen definierten Zwischen- und Endzustand überführt. Die graphische Abbildung von Objekten oder Zuständen kann in Form einer realen, einer vereinfachten oder einer symbolischen Darstellung erfolgen. Eine weitere Unterscheidung für die jeweilige Abbildungsart kann durch unterschiedliche Ausgabeformen geometrischer Elemente wie Punktformen, Linienarten, Flächenmuster und verschiedene Farbgestaltungen durchgeführt werden.

Am Beispiel von CAPSY wird im folgenden ein System für technologische Planung vorgestellt, das im graphischen Dialog die Planung verschiedener Fertigungsverfahren erlaubt. In Bild 4.2.2-3 ist eine Systemübersicht dargestellt [20].

```
+-------------------------------------------+
|  WAHRNEHMUNGSBEZOGENE GRUNDLAGEN          |
|  ●  Darstellen großer Datenmengen         |
|  ●  Hervorheben,Unterscheiden von Merkmalen|
|  ●  Aufzeigen von Zusammenhängen           |
|  ●  Schnelles Erkennen und Bewerten        |
|  ●  Fördern von Assoziationen              |
|  ●  Fördern des 'Erinnerungs' Gedächtnisses|
|  ●  Verbessern der Mensch-Maschine-Kommunikation |
+-------------------------------------------+

+-------------------------------------------+
|  PLANUNGSPROZESSBEZOGENE VORTEILE         |
|  ●  Transparenz des Ablaufes              |
|  ●  Anschaulichkeit der Ergebnisse        |
|  ●  Verbesserung der Kontrollmöglichkeiten|
|  ●  Vereinfachte Funktionssteuerung       |
|  ●  Erhöhte Entscheidungssicherheit       |
|  ●  Erhöhte Benutzerakzeptanz             |
+-------------------------------------------+

+-------------------------------------------+
|  ARBEITSPLANUNGSBEZOGENE AUSWIRKUNGEN     |
|  ●  Qualitätsverbesserung der Planungsergebnisse|
|  ●  Verkürzter Planungsdurchlauf          |
|  ●  Anschauliche Fertigungsunterlagen     |
|  ●  Reduzierte Maschinenrüstzeiten        |
+-------------------------------------------+
```

*Bild 4.2.2-2: Vorteile der Grafikanwendung für die Arbeitsplanung [20]*

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 101

# Anwendungssysteme

## GEOMETRISCHER MODELLIERER

```
+-----------------------------------+
| DREIDIMENSIONALE PRODUKTMODELLE   |
|                                   |
|    [Cylinder]     [Plate]         |
+-----------------------------------+
```

## ARBEITSPLANUNGSSYSTEM CAPSY

### CAPSY-WERKSTÜCKMODELLE

```
+-------------------------+-------------------+------------------+
|      ROTATIONSTEILE     |     BLECHTEILE    |    KUBISCHE TEILE|
+-------------------------+-------------------+------------------+
|          [Drawing]      |     [Drawing]     |      [Drawing]   |
+-------------------------+-------------------+------------------+
```

### CAPSY-PLANUNGSPROZESSOREN

```
+--------------------+------------------+------------------+
|       DREHEN       |    SCHACHTELN    |       BOHREN     |
+--------------------+------------------+------------------+
|       BOHREN       |  BRENNSSCHNEIDEN |      FRÄSEN      |
+--------------------+------------------+------------------+
|     NC-DREHEN      |  NC-BRENNSSCHNEIDEN                  |
+--------------------+------------------+------------------+
|       PRÜFEN       |    NC-NIBBELN                         |
+--------------------+------------------+------------------+
|                   |     NC-STANZEN                         |
+--------------------+------------------+------------------+
|                   |  NC-LASERSCHNEIDEN                     |
+--------------------+------------------+------------------+
```

### CAPSY-AUSGABEPROZESSOR

```
+-------------------+---------------------------+----------------+----------------+
|   ARBEITS-PLAN    |   GRAPHISCHE PROZESS-     |     NC-DATEN   | FERTIGUNGS-    |
|                   |       DARSTELLUNG         |                | ANWEISUNG      |
+-------------------+---------------------------+----------------+----------------+
```

Bild 4.2.2-3: Arbeitsplanungssystem CAPSY [20, 23, 24]

---

## Page 102

# Anwendungssysteme

Zur Planungsdurchführung und Ermittlung der Fertigungsdaten werden die nach Fertigungsverfahren und Technologien gegliederten CAPSY-Planungsprozessoren aufgerufen. Die einzelnen Verarbeitungsprogramme werden durch ein übergeordnetes Steuerprogramm verknüpft. Derzeit stehen Programmbau-steine zur Planung der Bearbeitung von Rotationsteilen, Blechteilen und kubischen Bauteilen auf konventionell und numerisch gesteuerten Werkzeugmaschinen zur Verfügung.

Für Bearbeitungsverfahren, die noch nicht mit dem System CAPSY geplant werden, besteht die Möglichkeit, die Arbeitsplandaten im Dialog einzugeben, sodass ein vollständiger Arbeitsplan erstellt werden kann.

Im Rahmen der integrierten Informationsverarbeitung können die Werkstückdaten von dem volumenorientierten geometrischen Modellierer COMPAC übernommen werden.

Die Planungsergebnisse werden sowohl in fertigungsverfahrensspezifisch aufbereiteten Basisarbeitsplänen, grafischen Darstellungen der Bearbeitungsprozesse und die NC-Daten in CLDATA-Form ausgegeben. Außerdem werden sie zur weiteren rechnerintegrierten Informationsverarbeitung bereitgestellt.

Der Planungsablauf für konventionelles Drehen beginnt mit dem Anfordern der Werkstückdaten und der Abbildung des Bauteils auf dem Bildschirm. Mit Hilfe des Dialogs und der grafischen Darstellungen des jeweiligen Planungszustands werden die einzelnen Ermittlungsschritte gesteuert und kontrolliert. Folgende Teilschritte werden während des Planungsvorgangs zyklisch durchlaufen:

- Eingabe organisatorischer Daten.
- Festlegung der Werkstücklage für die Einspannung, Auswahl der Spannmittel und Bestimmung der Spannflächen.
- Abgrenzung einzelner Bereiche am Werkstück, die bei der jeweiligen Einspannung zu bearbeiten sind.
- Auswahl der Werkzeuge.
- Automatisches Aufbereiten der Werkstückgeometrie zur jeweiligen Bearbeitungsgeometrie.
- Schnitt- und Werkzeugwegermittlung innerhalb der abgegrenzten Bearbeitungsbereiche.
- Ermittlung der Fertigungszeiten.
- Aktualisierung der bearbeiteten Rohteilkontur.
- Erstellen der Fertigungsunterlagen.

Einen Planungsablauf für konventionelles Drehen enthält Bild 4.2.2-4.

---

## Page 103

# Anwendungssysteme

![Graphische Zwischenausgabe bei der Planung für die konventionelle Drehbearbeitung](Bild 4.2.2-4)

Bild 4.2.2-4: Graphische Zwischenausgabe bei der Planung für die konventionelle Drehbearbeitung\[23\]

Die Planung von Bohroperationen an kubischen Bauteilen erfordert eine problemorientierte Aufbereitung der Produktdaten für das Planungssystem. Ausgehend von einer dreidimensionalen rechnerinternen Darstellung des Werkstückes wird eine aufgabenspezifische Datenbasis für das System CAPSY erzeugt. Die Durchführung der Planung beginnt mit der Darstellung des 3D-Werkstückmodells. Nach der grafisch-interaktiven Identifikation der zu planenden Bohrung wird diese als Schnitt dargestellt. Die Planung der Bohrung mit der Ermittlung der einzelnen Bearbeitungsoperationen und der Vorgabedaten sowie die entsprechende Aktualisierung der jeweiligen Bearbeitungszustände erfolgt dann in derselben Kommunikationsform wie die Planung anderer Verfahren mit dem CAPSY-System, Bild 4.2.2-5. Die Planungsergebnisse werden als Basisarbeitsplan ausgegeben.

---

## Page 104

# Anwendungssysteme

Um Blechteile wirtschaftlich zu fertigen, müssen sie technologisch maßgerecht bei geringem Verschnitt, das heißt mit möglichst geringen Leerräumen zwischen den Werkstücken auf der Blechtafel angeordnet werden. Die Werkstücke werden bei der Schachtelplanung mit Hilfe grafisch-interaktiver Manipulationen, unterstützt durch automatische Anordnungsfunktionen und Überprüfungen, auf der Blechtafel positioniert. **Bild 4.2.2-6** zeigt einen Ausschnitt aus einem Planungslauf; oben werden die für diese Schachtelplanerstellung vorausgewählten Werkstücke gleichen Materials und gleicher Blechdicke dargestellt. Der jeweils aktuelle Blechtafelausnutzungsgrad kann jederzeit abgerufen werden.

```
+--------------------------------+
|       BOHRUNG IDENTIFIZIEREN   |
|                                |
|   +-----+                      |
|   |     |                      |
|   |     |                      |
|   /     /                      |
|  +-----+                       |
|                                |
|                                |
+--------------------------------+
              |
              V
+--------------------------------+
| BOHRUNG DARSTELLEN UND PLANEN  |
|                                |
| BOHRBEARBEITUNG...: ZB         |
| ZENTRIERBOHREN                   |
| ZENTRIERBOHRER....: 54         |
| VORSCHLAG                      |
| ZENTRIERTIEFE: 3,5mm            |
| AUSFÜHREN?.........:            |
+--------------------------------+
```

**Bild 4.2.2-5**: *Identifikation und Planung einer Bohrbearbeitung*

---

## Page 105

# Anwendungssysteme

Beim Festlegen der Teile auf der Blechtafel wird überprüft, ob der vorgewählte Mindestabstand zwischen den Teilen eingehalten wird und die einzelnen Teile sich nicht überlagern. Parallel zur Verschachtelung werden die Werkstücke in einer Auftragsdatei verwaltet.

Ausgangsbasis für die Brennschneidplanung ist der Schachtelplan. Nach Eingabe der Brennschneidmaschine wird grafisch-interaktiv die Brennschneidfolge festgelegt. Hierzu wird vom Planer das gewünschte Werkstück identifiziert, die Umlaufrichtung des Schneidbrenners um das Werkstück, der Anschnittfahnentyp und die Lage des Anschnittes gewählt. Die Schneidwege und die Eilgangswege werden automatisch generiert.

![Photo: Schachtelplanerstellung](https://scanned_image_placeholder)
    
Bild 4.2.2-6: _Schachtelplanerstellung [46]_

---

## Page 106

# Anwendungssysteme

## 4.2.3 NC-Programmierung

Der wirtschaftliche Einsatz von NC-Werkzeugmaschinen wird bei der Erfüllung aller technischen und organisatorischen Voraussetzungen im wesentlichen durch ihre Programmierung bestimmt. Das Fertigungssystem kann somit nur in enger Verbindung mit der Informationserstellung betrachtet werden, Bild 4.2.3-1. Die Informationserstellung umfaßt alle Arbeitsoperationen einer Werkzeugmaschine, die zu einem unmittelbaren Arbeitsfortschritt bei der Umwandlung eines Werkstücks vom Rohzustand in den Fertigzustand beitragen. Die rechnerunterstützte Ermittlung des Arbeitsablaufs beinhaltet die Bestimmung von Art und Reihenfolge dieser Operationen. Darin ist die Ermittlung der optimalen Zuordnung der Werkzeugmaschine, Werkzeuge und Spannmittel zur Fertigungsaufgabe eingeschlossen.

Innerhalb eines Programmiersystems ist das Ergebnis der Arbeitsablaufermittlung das auf das Fertigungssystem bezogene Fertigungsprogramm. Es umfaßt alle Schalt-, Weg- und Hilfsinformationen, die zur Steuerung des Fertigungssystems Werkzeugmaschine erforderlich und damit für die Durchführung des Fertigungsprozesses bestimmend sind.

```mermaid
flowchart TD
    FERTIGUNGSAUFGABE --> PROGRAMMIERSYSTEM
    PROGRAMMIERSYSTEM -->|Festlegung des Arbeitsablaufes| FERTIGUNGSPROGRAMM
    FERTIGUNGSPROGRAMM --> FERTIGUNGSSYSTEM
    FERTIGUNGSSYSTEM -->|Durchführung des Fertigungsprozesses| FERTIGTEIL
    ROHTEIL --> FERTIGUNGSSYSTEM

    subgraph FERTIGUNGSSYSTEM
        direction TB
        WERKZEUGMASCHINE
    end
```

*Bild 4.2.3-1: Verknüpfung von Programmier- und Fertigungssystem[2]*

---

96

---

## Page 107

# Anwendungssysteme

```mermaid
graph TB
    A(FERTIG-AUFTRAG) --> B[TEILE-PROGRAMM]
    B --> C(PROGRAMMIER-SPRACHE)
    B --> D[(Processor \\ (Ermittlung geom \\ und techn Daten))]
    D --> E(CLDATA \\ (Werkzeugmasch \\ neur.))
    E --> |EDV| F(Postprocessor)
    E --> G(Postprocessor \\ Anpassung an WZM)
    E --> H(Postprocessor)
    F --> I(Fertigungs-\\informationen)
    G --> I 
    H --> I 
    I --> J(Fertigungssystem)
    J --> K(Rohteil)
    J --> L(Fertigteil)
    D --> M(Werkzeugdatei)
    D --> N(Werkstoffdatei)
    D --> O(Maschinendatei)
```

**Bild 4.2.3-2: Ablauf der NC-Programmierung [25]**

Die NC-Programmierung kann manuell und maschinell durchgeführt werden. Manuelle Programmierung kann nur bei relativ einfachen Aufgabenstellungen fehlerfrei erfolgen. Mit steigender Komplexität der Bearbeitungsaufgabe ist die maschinelle Vorgehensweise zu bevorzugen. Daten, die ständig zur maschinellen Verarbeitung erforderlich sind, umfassen Maschinen-, Werkzeug-, und Werkstoffdaten. Die Verarbeitung des Teileprogramms erfolgt unter Zuhilfenahme der genannten Informationen und führt zur Ausgabe der Werkzeug- wegbeschreibung (CLDATA, Cutter Location Data), die ohne Berücksichtigung der Randbedingungen einer speziellen Werkzeugmaschine erfolgt. Mit Hilfe von Postprozessoren wird die werkzeugmaschinenneutrale Ausgabe an die für die Fertigungsaufgabe vorgesehene Werkzeugmaschine angepasst. **Bild 4.2.3-2** stellt den Ablauf der maschinellen Programmierung dar. Unter der Voraussetzung, daß das Fertigungsverfahren und die einzusetzende Werkzeugmaschine bereits vorher festgelegt werden, umfaßt die Teileprogrammerstellung folgende Schritte [26]:

---

## Page 108

# Anwendungssysteme

- Planung des Bearbeitungsablaufs und der Werkstückaufspannungen,
- Auswahl der geeigneten Werkzeuge,
- Ermittlung der Zerspannungsdaten unter Berücksichtigung der Einflußgrößen von Werkstück, Werkzeug und Maschine,
- Berechnung der Werkzeugwege bei Vermeidung möglicher Kollisionen mit dem Werkstück und seiner Aufnahme,
- Verschlüsseln der Steuerinformationen entsprechend dem Eingabecode der numerischen Steuerung.

Mittels Makro- beziehungsweise Unterprogrammtechnik, Preprozessoren, Entscheidungstabellentechnik und Assembler- beziehungsweise Basis-Makros in CNC-Steuerungen läßt sich die Wirtschaftlichkeit bei der Teileprogrammerzeugung erhöhen.

Als Beispiel für ein NC-Programmiersystem, das auch technologische Daten ermittelt, kann das EXAPT-System herangezogen werden. Es ist für Nibbeln, Bohren, Fräsen, Drehen und Brennschneiden ausgelegt. Bild 4.2.3-3 gibt einen Überblick über das Leistungsspektrum des Systems. Mittels einer speziellen Kopplung CADCPL, die auf dem standardisierten Datenformat IGES aufbaut, kann eine direkte Verbindung zu zweidimensionalen Geometrieverarbeitungssystemen aufgebaut werden. Eine derartige Kopplung ist auch mit dem System TECHNOVISION realisiert.

Die Werkstattprogrammierung stellt eine Ergänzung der Programmiermöglichkeiten von NC-Werkzeugmaschinen dar. Durch die Einführung der CNC-Steuerung und des Mikroprozessors wurde es möglich, die Rechenfähigkeit des Steuerungsrechners zur direkten Programmierung an der Maschine zu nutzen. Die Programmierung in der Werkstatt hat den Vorteil, daß die Einführung der NC-Technologie ohne organisatorische Änderungen im Fertigungsbereich und ohne Folgesinvestitionen für einen Programmierplatz und einen Werkzeugeinstellplatz erfolgen kann.

---

## Page 109

# Anwendungssysteme

## EXAPT-NC-PROGRAMMIERSYSTEM

MODULAR - AUTOMATISCHE TECHNOLOGIEPLANUNG - UNIVERSELL

SYSTEMLEISTUNGEN

```plaintext
+----------------------------+
| Firmenspezifische          |
| Technologie                |
+----------------------------+
| Verfahren zur              |
| Integration von            |
| Firmenmethoden             |
+----------------------------+
| Arbeitsablauf-             |
| ermittlung                 |
+----------------------------+
| Werkzeug-                  |
| ermittlung                 |
+----------------------------+
| Schnittwert-               |
| ermittlung                 |
+----------------------------+
| Vollautomatische           |
| Schnittweg-                |
| ermittlung                 |
+----------------------------+
| Halbautomatische           |
| Schnittweg-                |
| ermittlung                 |
+----------------------------+
| Erleichterte               |
| Programmierung             |
| von Werkzeugwegen          |
+----------------------------+
```

```plaintext
INTEGRIERTE FIRMENSPEZIFISCHE PROGRAMME

     +---------------------------------+
     |                                 |
     |  STANDARD-TECHNOLOGIEBAUSTEINE  |
     |                                 |
     +---------------------------------+

GRUNDLEGENDES - UNIVERSELL EINSETZBAR

+-------------------------------------+
|   NIBBELN   BOHREN   DREHEN         |
|             FRÄSEN   BRENSCHNEIDEN  |
+-------------------------------------+
```

*Bild 4.2.3-3: Einsatzbereich des EXAPT-Systems[46]*

Die entwickelten Werkstattprogrammiersysteme lassen sich in Abhängigkeit von der Systemstruktur in zwei Hauptgruppen aufteilen. Die erste Gruppe umfaßt Handeingabesteuerungen, deren Programmiermöglichkeiten durch die jeweilige Anpassung an die CNC-Steuerung kennzeichnend ist. Die Steuerdatendefinition und deren Interpretation in der CNC-Steuerung ist vom Steuerungshersteller auf den gegebenen Anwendungsbereich zugeschnitten.

---

## Page 110

# Anwendungssysteme

Die strukturelle Gliederung in Programmier- und Steuerungssystem ist das kennzeichnende Merkmal bei der zweiten Gruppe von Werkstattprogrammiersystemen. Beide Systeme bilden zwar eine funktionelle Einheit, sind aber weitgehend unabhängig voneinander lauffähig. Die Programmiermöglichkeiten können in diesem Fall speziell auf die Erfordernisse der zu steuernden Werkzeugmaschine abgestimmt werden, ohne das Steuerungssystem zu beeinflussen. Mit Hilfe des Programmiersystems werden Teileprogramme erstellt, in Steuerdaten umgesetzt und an das Steuerungssystem übertragen. Das Steuerungssystem hat dann die Aufgabe, diese Steuerdaten auszuführen. Durch die eindeutige Schnittstelle zwischen beiden Teilsystemen ist die Entwicklung des Programmiersystems nicht an die Entwicklung des Steuerungssystems gebunden.

Unabhängig von der direkten Programmierung an der Maschine muß auf jeden Fall auch die Programmierung mittels eingeführter NC-Programmiersysteme möglich sein. Die externe Programmierung wird auch künftig bei mehreren NC-Maschinen, umfangreichen Teileprogrammen und schwierigen Werkstückkonturen ihren Einsatzbereich behalten. Vor allem bei integrierter rechnerunterstützter Konstruktion und NC-Programmierung ergeben sich wirtschaftliche Vorteile.

Mit Hilfe eines Simulationssystems kann das erstellte NC-Programm auf Korrektheit geprüft und optimiert werden, Bild 4.2.3-4. Dadurch kann die Belegungszeit der Maschinen für den Test neuer Programme klein gehalten werden.

Der Schwierigkeitsgrad der in der Werkstatt beschreibbaren Werkstücke wird zum einen durch die Qualifikation des Bedienungspersonals und die Umweltbedingungen der Werkstatt, zum anderen aber ganz entscheidend durch die gewählte Programmiersprache und den Bedienungskomfort bestimmt.

Die Archivierungsmöglichkeit der Teileprogramme schließt die externe Programmierung in der systemeigenen Programmiersprache ein. Ein interessanter Aspekt der Werkstattprogrammierung ist, daß sowohl an der Maschine als auch in der Arbeitsplanung die gleiche Programmiersprache verwendet werden kann. Zur Korrektur und Optimierung der extern erstellten Bearbeitungsprogramme bietet sich dem Maschinenbediener der gleiche Programmierkomfort wie dem Programmierer in der Arbeitsplanung. Programmänderungen können daher einfach, schnell und sicher durchgeführt werden.

---

## Page 111

# Anwendungssysteme

```mermaid
flowchart TD
    A[Programmiersystem] -->|Daten| SS(Simulationssystem)
    B[CAD-System] -->|Daten| SS(Simulationssystem)
    subgraph SS [SIMULATIONSSYSTEM]
        RE[Rechnergeführter Eingabedialog]
        SZ[Spannmittel-zuordnung] <--> SD[Spannmitteldaten]
        WZ[Werkzeug-zuordnung] <--> WD[Werkzeugdaten]
        WA[Werkstoffangaben] <--> WF[Werkstoffdatei]
        RD[Roheildaten]
        NP[NC-Programm]
    end
```
    
- **Programmiersystem:**
  - Spannmittelzuordnung
  - Rohteildaten
  - Werkzeugzuordnung
  - Werkstoffangaben
  - NC-Programm

- **CAD-System:**
  - Rohteildaten
  - Werkzeugdaten
  - Spannmitteldaten
  - Werkstoffangaben
  - Fertigteilgeometrie

_Bild 4.2.3-4: Dynamische Simulation bei der Werkstattprogrammierung [26]_

---

## Page 112

# Anwendungssysteme

## 4.2.4 Roboterprogrammierung

Roboter werden beim Stand der Technik hauptsächlich nach der Teach-in-Methode programmiert. Dazu wird der Roboter selbst benötigt und mittels eines eigens dafür entwickelten Eingabegerätes so bewegt, wie es der geplante Vorgang erfordert. Die dabei angesteuerten Koordinaten sowie Geschwindigkeiten, Beschleunigungen und Schaltfunktionen werden in das Programm übernommen und sind nach dem Programmieren immer wieder abrufbereit. Bei der off-line-Programmierung wird der Roboter nicht selbst während des Programmiervorgangs benötigt, sondern es wird entweder mit einer Sprache oder mit grafisch-interaktiven Sichtgeräten eine bewegungsorientierte oder aufgabenorientierte Programmierung durchgeführt. Bewegungsorientierte Programmierung bedeutet das Verfahren des sogenannten Tool Center Points von A nach B und so fort, aufgabenorientierte Programmierung dient der Problemlösung im Rahmen einer Technologie wie Schweißen, die von den Bewegungsmöglichkeiten Gebrauch macht. Hauptaufgaben der off-line-Roboterprogrammierung mit grafischen Sichtgeräten liegen in der Beschreibung des Roboters und seiner Steuerung, sowie der „Welt”, das kann eine flexible Fertigungszelle sein oder eine ganze Fabrikanlage. Zweck dieser Beschreibungen ist es, die möglichen Kollisionsbereiche erkennen zu und für die Programmierung zu vermeiden. Dazu ist die Simulation des Bewegungsablaufs und ihre grafische Darstellung mit sogenannten 3D-Sichtgeräten besonders vorteilhaft. **Bild 4.2.4-1** enthält das Konzept eines off-line-Roboter-Programmiersystems.

Die große Bedeutung der Anwendung geometrischer Modelle für das off-line-Programmieren wird aus folgendem Beispiel erkennbar. Mit Hilfe des APS-GM-Systems ist eine Automobilkarosserie beschrieben worden [29]. Die Aufgabenstellung sieht Punktschweißen als Technologie vor. Die Schweißzange muß dazu jeweils in Richtung des Normalvektors auf der Oberfläche aufsetzen. Zunächst kann die Schweißzange positioniert und vom Planer manipuliert werden. Sind von ihm alle Positionen der Schweißzange überprüft, dann kann die Simulation unter Einbeziehung des Roboters erfolgen. Der mit COMPAC dargestellte Roboter kann aufgrund der Simulation der Steuerung alle tatsächlich ausführbaren Bewegungen bereits am Bildschirm ausführen, **Bild 4.2.4-2**. Die Darstellung erfolgt mit allen Kanten, weil ein Ausblenden während des Simulationsvorganges zu zeitaufwendig wäre.

Durch die Simulation des Roboters kann überprüft werden, ob Kollisionsprobleme auftreten. Insbesondere die Drehmöglichkeit der Darstellung während der Simulation gibt eine Beurteilungsmöglichkeit für jeden Arbeitsschritt.

---

## Page 113

# Anwendungssysteme

## Grafik

```mermaid
graph TB
    subgraph BENUTZEROBERFLÄCHE
        Zellenentwurf
        Programmieren
        Simulation/Test
        Datenbank
        Modelle
        IR-Kopplung
        Grafik
    end

    subgraph SYSTEMSTEUERUNG
        A[Fertigungs-Zellenentwurf] --> B
        B[IR-Programm Erzeugung] --> C[IR-Programm Simulation/Test]
        C --> D[Grafik]
        A --> E[Datenbank\nGeometrie\nTechnologie\nPlanung]
        C --> F[Modelle\nBewegung\nKinematik\nGestalt]
        D --> G[Kopplung IR]
    end
```

### Bild 4.2.4-1: Konzept eines off-line-Roboter-Programmiersystems [27]

### Bild 4.2.4-2: Robotersimulation beim Punktschweißen [28]

[Photo: Wireframe model of a robot arm and part of a car body]

---

## Page 114

# Anwendungssysteme

Eine echtzeitorientierte Sichtgeräteanwendung mit schattierten Darstellungen könnte zukünftig die Visualisierung bei der Bewegungssimulation noch verbessern. *Bild 4.2.4-3* enthält als Studienobjekt einen mit COMPAC erstellten farbschattierten Industrieroboter[29].

![Photo: Farbschattierte Roboterdarstellung](image-url-placeholder)

*Bild 4.2.4-3*: Farbschattierte Roboterdarstellung[29]

---

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 115

# Integrierte technische Datenverarbeitung

## 5.1 Deutung der Integration

Für die Bereiche Konstruktion und Arbeitsplanung ist nach den Maßnahmen des Systematisierens und Klassifizierens der Einsatz von Programmsystemen zur rechnerunterstützten Aufgabenbearbeitung ein bevorzugtes Mittel zur Steigerung der Produktivität. Hierfür steht eine Vielzahl von Systemen zur Verfügung, mit denen meist Teilaufgaben automatisiert bearbeitet werden. Unter dem Aspekt weitergehender Integrationsmaßnahmen, wie sie durch den Begriff CIM (Computer Integrated Manufacturing) als Ausdruck für die rechnerintegrierte Fabrik angestrebt werden, gehen die integrierenden Funktionen über Konstruktion und Arbeitsplanung hinaus. Erfaßt wird der gesamte technische Bereich, der mit den Informationsflüssen der Administration verknüpft werden muß [30].

Für spezielle Aufgaben werden schon mit singulären Systemen erhebliche Produktivitätssteigerungen hinsichtlich Durchlaufzeit, Reproduzierbarkeit und Vermeidung von Routinetätigkeiten erzielt. Mit einer Verkettung von Einzelsystemen für eine zusammenhängende rechnerunterstützte Aufgabenbearbeitung läßt sich aufgrund des reduzierten Eingabeaufwandes eine allgemeine Steigerung der Produktivität erzielen.

Abhängig von der Betrachtungsweise enthält der Begriff Integration unterschiedliche Bedeutungen:

- Das Zusammenfassen von Teilen zu einem Ganzen als Vorgang, das heißt eine aktive beziehungsweise vorgangsbezogene Betrachtungsweise.

- Das Ergebnis des Zusammenfassens als Zustand, das heißt eine passive beziehungsweise zustandsbezogene Betrachtungsweise.

Im Zusammenhang mit der Integration sind damit für die rechnerunterstützte Konstruktion und Arbeitsplanung zwei Aufgabenstellungen zu nennen:

- Gestaltung eines integrierten CAD/CAM-Systems mit Definition der Planungsfunktionen und der informationsbezogenen Verknüpfung von Teilfunktionen zu einem ablauforientierten Gesamtsystem.

- Einbeziehung eines integrierten CAD/CAM-Systems in die betrieblichen Abläufe unter Berücksichtigung der organisatorischen Anforderungen.

Die Aufgabenverknüpfung kann mit unterschiedlichem Automatisierungsgrad erfolgen. Beim Einsatz isolierter Systeme dient das Ergebnis dem Bearbeiter zur

105

---

## Page 116

# Integrierte technische Datenverarbeitung

---

Beschreibung der Aufgabe für das nächste Teilsystem. Eine Integration kann hierbei nur personell erfolgen.

Bei kommunizierenden Systemen erfolgt eine automatische Datenübertragung zwischen den Einzelsystemen, das heißt der rechnerunterstützte Informationsfluß ist integriert. Die Ergebnisse der Einzelsysteme werden für das jeweils nachfolgende Teilsystem als Aufgabenstellung verwendet. Zwischen den Einzelsystemen kann eine Veränderung der Informationen vorgenommen werden – entweder automatisch durch Kopplungsbausteine oder durch Eingriff des Bearbeiters.

Bei integrierten Systemen erfolgt die Verknüpfung der Teilsysteme nicht personell, sondern durch Verwendung von Programmen oder Systemteilen.

Als Unterscheidungsmerkmal der kommunizierenden und integrierten Systeme gegenüber umfassenden Gesamtsystemen ist die weiterhin bestehende Einsatzmöglichkeit der Einzelsysteme zu nennen.

Zur Erzeugung von Produkten bestehen im Unternehmen geometrisch und administrativ ausgerichtete Informationsflüsse, Bild 5.1-1. Sie enthalten im wesentlichen Produktdaten, wobei die geometrischen Daten wie Geometrie, Topologie, Dimension und organisatorischen Daten wie Nummerung, Klassifizierung durch technologische Daten wie Bearbeitung, technologische Eigenschaften und kommerzielle Daten wie Kosten, Lieferant ergänzt werden. Für die Bereiche Konstruktion und Arbeitsplanung stehen die geometrischen Produktdaten im Vordergrund. Die Produktdaten werden in einzelnen Unternehmensbereichen erzeugt und in die vorhandenen Informationsflüsse eingebracht. Durch die Informationsflüsse stehen die Funktionsbereiche des Unternehmens in Beziehung zueinander. Dies gilt für die Aufgabenbearbeitungen mit konventionellen Hilfsmitteln ebenso wie beim Einsatz von Datenverarbeitung.

---

106

---

## Page 117

# Integrierte technische Datenverarbeitung

```mermaid
flowchart TD
    A[GEOMETRIEORIENTIERTER DATENFLUSS] --> B(Konstruktion)
    B --> C(Arbeitsplanung)
    C --> D[Vertrieb]
    C --> E(Einkauf)
    C --> F[Fertigungssteuerung]
    D -->| | F
    E -->| | C
    F -->| | C
    F --> G[Fertigung]
    G --> H[Qualitätskontrolle]
    H --> G
    G --> I[Betriebsdatenerfassung]
    I --> J[Rechnungslegung]
    J --> K[Versand]
    K --> D
    J --> E
    E -->| | H
    J -->| | I
    style A fill:none,stroke:#333,stroke-width:2px
    style L fill:none,stroke:#333,stroke-width:2px
    L[ADMINISTRATIONSORIENTIERTER DATENFLUSS]
```

_Bild 5.1-1: Informationsflüsse im Unternehmen [8]_

107.

---

## Page 118

# Integrierte technische Datenverarbeitung

## 5.2 Datenbanken als Integrationsmittel

Der Datenaustausch zwischen den technischen Funktionsbereichen erfolgt bei konventioneller Bearbeitung durch die Weitergabe von Konstruktions- und Fertigungsunterlagen, bei einer integrierten rechnerunterstützten Bearbeitung über den automatisierten Informationsfluß zwischen den CAD/CAM-Teilsystemen.

Neben den Anforderungen, die man an eine Tätigkeit stellt, muß man die Ausprägungen der für die Integration relevanten CAD/CAM-Systeme berücksichtigen. Solche Ausprägungen sind die Aufgaben der Systeme in Form von Konstruktionsaufgaben, Arbeitsplanungsaufgaben, die Art der Aufgabendurc̈hführung wie Integrationsumfang, Planungsprinzip, Betriebsart, die Softwaresystemgestaltung entsprechend dem Einsatzbereich, Organisationsform, Hardwareausrichtung, Softwarearchitektur und die Hardwaresystemgestaltung, bestimmt durch Rechner und Peripheriegeräte.

Die Vorteile der Anwendung von Datenverarbeitungsanlagen zur Aufgabenbearbeitung sind zunächst ohne Einbeziehung von Integrationsmaßnahmen die folgenden:

- reduzierte Bearbeitungszeiten,
- reduzierte Routinetätigkeiten,
- verbesserte Ergebniseinaügkeit,
- gute Reproduzierbarkeit,
- Ermöglichung von Iterationsvorgängen,
- Durchführbarkeit von Simulationsläufen und
- Ausführbarkeit von manuell nicht durchführbaren Berechnungen wie FEM.

Unter zusätzlicher Wirkung von Integrationsmaßnahmen kommen weitere Vorteile hinzu:

- automatische und damit auch fehlerfreie Informationsweitergabe,
- reduzierbare Ruhe- und Übergabezeiten zwischen den Einzelaufgaben,
- Vermeidung von Informationsverlusten,
- Iterationsmöglichkeiten über mehrere Bereiche,
- Änderungsmöglichkeiten über mehrere Bereiche.

Als Basis für eine Integration dienen gemeinsam nutzbare Daten, die gemäß _Bild 5.2-1_ der Konstruktion, Arbeitsplanung, Arbeitssteuerung und Fertigung zur Verfügung stehen. Als Organisationsform für den Zugriff von Daten aus verschiedenen Aufgabenbereichen bieten sich Datenbanksysteme an.

---

## Page 119

# Integrierte technische Datenverarbeitung

Ein Datenbanksystem hat die Aufgabe der langfristigen Datenspeicherung. Die Datenspeicherung kann in unterschiedlichen Datenbasen erfolgen. Eine Datenbasis ist eine für bestimmte Aufgaben angelegte Datenmenge.

Administrative Datenbasen sind Archive, mit denen Dokumente wie Zeichnungen, Arbeitspläne und Stücklisten verwaltet werden können. Sie ersetzen die konventionellen Archive. Daher müssen sie mit Möglichkeiten zum Identifizieren, Klassifizieren, Speichern und Wiederauffinden sowie zur Reproduktion versehen sein.

```ascii
                   Ergonomie               
               __________________        
              /                  \         
   Fertigung |                  | Konstruktion
             |   Bearbeitung    |   
   Montage   |                  | Gestaltung      
             |   Konzept-       |   
             |   erarbeitung    | 
             \__________________/   
                  Prinzip-       
                  erarbeitung    
              
         Qualität                   Detaillierung        
         kontrolle                      
                                     
     ________________________________
    |                                |
Arbeitsfortschritts-       Verfahrens-
  überwachung               planung              
         ________________________________        
    |                                |
  Material-               Arbeitsvorgangs-
 steuerung                 bestimmung
        
       Kapazitäts-        Qualitäts-     
         planung         planung               

        _______________________________
       |                               |
     Termin-                           Arbeits-
     planung                          mitteil-
                                      planung   
Arbeitssteuerung                      Arbeitsplanung      
                        
 Berufliche Aus- und              Produktivität    
 Fortbildung        
```

**Bild 5.2-1**: Nutzung gemeinsamer Daten für Funktionsbereiche der Auftragsabwicklung [31]

---

## Page 120

# Integrierte technische Datenverarbeitung

Technologieorientierte Datenbasen werden mit Hilfe von Tabellen und Registern mit Angaben über Werksnormen, nationale und internationale Normen, Vorschriften, Werkstoffwerte, Fertigungs- und Relativkosten gebildet.

Produktorientierte Datenbasen enthalten die zur vollständigen Beschreibung von Produkten erforderlichen Daten.

Programmorientierte Datenbasen enthalten temporäre Daten, die nur für die Verarbeitung innerhalb eines Programms relevant sind.

Zugriffsbedingungen und eine Steuerung von Prioritäten schützen bei einem Mehrbenutzerbetrieb die gespeicherten Daten. Bei verteilten Datenbanken kann die Zugriffsberechtigung auf lokale und entfernte Datenbasen ausgelegt sein.

Es werden netzwerkstrukturierte beziehungsweise CODASYL-ähnliche und tabellenstrukturierte beziehungsweise relationale Datenbanken unterschieden. Während die erstere für die Abspeicherung besonders großer Datenmengen geeignet ist, sind relationale Datenbanken infolge ihrer Abfrage- und Auswertemöglichkeiten von großem Interesse. Eine Kombination der Eigenschaften ist dadurch erreichbar, daß die Schnittstelle zur Anwendung relational ausgeführt wird, aber die Verarbeitung von Manipulationen und Abfragen mittels CODASYL-strukturierten Daten erfolgt. Als Beispiel für ein derartig aufgebautes Datenbanksystem wird SIBAS im folgenden beschrieben, Bild 5.2-2.

Mit Hilfe eines Definitions-/Redefinitions-Moduls wird die Datenbank strukturiert. Datenzugriffe werden über eine Datenmanipulationssprache vorgenommen. Diese kann sowohl von Standardanwendungen, wie einer relationalorientierten Abfragesprache oder einem Listengenerator, als auch von Anwenderprogrammen angesprochen werden. Damit können Datenbankinformationen geschrieben, gelesen, geändert und gelöscht werden. Für gleichzeitige Zugriffe sind Schutzmechanismen vorhanden. Es können einzelne Datensätze sequenziell, direkt über Schlüssel, über Schlüssel sortiert und über Verkettungen angesprochen werden. Weitere Merkmale des Datenbankkonzepts sind:

- **Datenintegration**, das heißt alle Daten sind in einem einzigen Zugriffsbereich verfügbar, anwendungsabhängige Ausschnitte aus der Datenbasis können für Einzelaufgaben extrahiert werden.

- **Flexibilität**, das heißt die Datenbankstruktur kann den Anforderungen entsprechend ausgelegt werden, nachträglich sind aber jederzeit Erweiterungen und Änderungen möglich.

---

## Page 121

# Integrierte technische Datenverarbeitung

- **Konsistenz**, das heißt die Widerspruchsfreiheit und Vollständigkeit des Datenbestands ist durch Einsatz von Transaktionskonzepten gewährleistet.
- **Parallelbetrieb**, das heißt konkurrierende Zugriffe auf den Datenbestand sind ohne Integrationsverletzung möglich, die Sperreinheiten können sehr klein gehalten werden.
- **Datensicherheit**, das heißt umfangreiche Recoverymechanismen sichern den Datenbestand bei Rechnerausfall.
- **Speicherungsunabhängigkeit**, das heißt die Datenbankstruktur ist unabhängig von den physikalischen Gegebenheiten, wie etwa Speichermedien, abgelegt.
- **Einsatz externer Softwarepakete**, das heißt wegen der neutralen Darstellung der Daten können auch anderweitig erstellte Softwaremoduln mit der Datenbank arbeiten.

Das System bietet zusätzlich eine Verarbeitungsart, bei der gleichzeitig oder abwechselnd auf eine oder mehrere lokale beziehungsweise entfernte Datenbanken zugegriffen werden kann.

```mermaid
flowchart TD
    A(Datenbank-\nPflege)
    B(Datenbank-\nDefinition)
    C(Anwendungs-\nprogramme)
    D(Abfragesprache)
    E(Datenbank-\nManipulation)
    F(Listengenerator)
    G(Datenbank-\nSteuerung)
    H(Data Dictionary)
    I(Datenbank)
    
    A --> H
    B --> H
    C --> H
    G --> H
    D --> E
    F --> E
    E --> H
    H --> I
```

*Bild 5.2-2: Systemaufbau der SIBAS-Datenbank*

---

## Page 122

# Integrierte technische Datenverarbeitung

## 5.3 Datenschnittstellen

Die Integration über eine Datenbank bietet sich für die Verknüpfung bestehender homogener und heterogener Teilsysteme an. Dabei kann die Integration mit einer gemeinsamen rechnerinternen Darstellung für alle Teilsysteme oder mit getrennten rechnerinternen Darstellungen für jedes Einzelsystem vorgenommen werden. Erfolgt die Integration der Einzelsysteme zu einem heterogenen Gesamtsystem ohne eine gemeinsame rechnerinterne Darstellung, so ist jedes der Einzelsysteme mit allen anderen, zu denen eine Informationsübertragung notwendig ist, über jeweils einen speziellen Kopplungsbaustein verbunden. Dies ist die einfachste Form, eine Integration von Einzelsystemen durchzuführen. Bei einer größeren Anzahl von Einzelsystemen steigt die Menge der benötigten Kopplungsbausteine rasch an. Ebenso müssen größere Datenmengen gespeichert und verwaltet werden, da jedes Einzelsystem die von ihm benötigten Informationen vollständig bereithält.

Bei der Verknüpfung der Einzelsysteme zu einem homogenen Gesamtsystem arbeiten alle Einzelsysteme direkt mit einer gemeinsamen rechnerinternen Darstellung und einer gemeinsamen Schnittstelle zu ihr. Aufgrund der Gleichheit bei Schnittstelle und rechnerinterner Darstellung kommt diese Integrationsform nur für neue Gesamtkonzepte zur Anwendung. Eine Anpassung vorhandener Einzelsysteme hätte erhebliche programmtechnische Eingriffe zur Folge. Von Vorteil ist die Vermeidung der Mehrfachspeicherung von Informationen, die entfallende Umsetzung von Informationen und die Vermeidung von Informationsverlusten durch Datenanpassung. Ebenso können Standardbausteine mit Zugriff auf die rechnerinterne Darstellung mehrfach verwendet werden.

Hat die Integration der Einzelsysteme ein heterogenes Gesamtsystem mit einer gemeinsamen Datenbasis zum Ziel, so ist jedes Einzelsystem über einen Kopplungsbaustein mit der gemeinsamen Datenbasis verbunden. Ein programmtechnischer Eingriff in die Einzelsysteme ist hierbei nicht notwendig, jedoch müssen die Informationen zwischen den Einzelsystemen und der gemeinsamen Datenbasis umgesetzt werden. Dies kann Informationsverluste zur Folge haben, weil beispielsweise die Darstellung der Topologie in den betroffenen Systemen unterschiedlich ist und nicht automatisch angepaßt werden kann. Über eine einheitliche Schnittstelle zur gemeinsamen Datenbasis ist der Zugriff aller Einzelsysteme zu den Gesamtinformationen gegeben. Allerdings muß, ebenso wie bei der homogenen Integration, die gemeinsame Datenbasis besonderen Anforderungen genügen.

Voraussetzung für die Nutzung einer gemeinsamen Datenbasis in einem heterogenen Gesamtsystem ist die Erzeugung und Verarbeitung von Dateninformationen zur Übertragung von Objektinformationen zwischen verschiedenen Teilsystemen.

---

## Page 123

# Integrierte technische Datenverarbeitung

CAD/CAM-Systemen [32]. Beispiele für Datenformate sind IGES (Initial Graphics Exchange Specification) und VDA-FS, die Flächenschnittstelle der deutschen Automobilhersteller. **Bild 5.3-1** enthält den Prozeß der Erzeugung und der Übernahme von IGES-Datenfiles. Ausgehend von der rechnerinternen Darstellung eines Systems wird ein Preprozessor zur Generierung des neutralen Datenfiles im IGES-Format angewendet. Die Anpassung des IGES-Formats an ein weiteres CAD/CAM-System erfolgt über einen sogenannten Postprozessor. Ein IGES-File ist in vorgegebene Abschnitte unterteilt. Der Startabschnitt enthält Kommentare beziehungsweise Mitteilungen an das Empfangssystem, der Global-Abschnitt führt eine Systemvoreinstellung durch, der Directory-Abschnitt enthält Eintragsadressen und Angaben zur Spezifizierung der Geometrie, der Parameter-Abschnitt nimmt Daten zu den zuvor spezifizierten Geometrieelementen auf. Der Schlußabschnitt gibt das Ende der IGES-Datei an und enthält Prüfnummern für die Anzahl der durch die einzelnen Dateiabschnitte belegten Datensätze. Teile von technischen Zeichnungen einer Spannpratze, die mit TECH2D und TECH3D erzeugt worden, sind mit Hilfe von IGES-Pre- und -Postprozessoren verarbeitet worden, deren Ergebnisse **Bild 5.3-2** zeigt.

```mermaid
flowchart LR
    A(Sendesystem\n\n2D/3D\nCAD/CAM\n1) --> B(IGES\n2D/3D\nPre-\nprozessor)
    B --> C[IGES-Datei\n\nStart\n\nGlobal\n\nDirectory\n\nParameter\n\nTerminate]
    C --> D(IGES\n2D/3D\nPost-\nprozessor)
    D --> E(Empfangssystem\n\n2D/3D\nCAD/CAM\n2)
```

_**Bild 5.3-1**: Erzeugung und Verarbeitung von IGES-Datenfiles_

---

## Page 124

# Integrierte technische Datenverarbeitung

```
   +-------------------------------------------------------------------+
   |                                                                   |
   |                   /-\           109                               |
   |                    |<------------------------------------>        |
   |                   45                                          A   |
   |             +-----------------------------+                       |
   |          /->|                             |                       |
   |         /    |                             |                       |
   |      3.2     |                             |                       |
   |     /        |                             |                       |
   |    3.2/      |                             |                       |
   |  /-|         |                             |                       |
   | /  |         |                             |                       |
   |    B         |                             |                       |
   |   ->         |                             |        +---+          |
   |  27|         |    +------+                 |        |   |          |
   | <- |         |    |      |                 |        |   |          |
   |    |         |    |  C   |                 |        |   |          |
   |    +---------|    |      |                 |        +---+          |
   |    |                                          ^                     |
   |  90| ---+    |-------------------------------|   |       +--+       |
   |    |     |                                     |       |  |       |
   |    +-----|                                     +-----> | /         |
   | 57 |     |                                                     10  |
   | 49 +-----|-----------+                               ---------|    |
   |   ----+  |  R 3  Ø 20 |                             20-----| |    |
   |     |  |              |                            /       | +--  |
   | 3.2 |  |              |--------------------+      /        |   ++ |
   | 3.7 +-------------------------------------   44--+       /         |
   +------------------------------------------------------------+      |
   |                                                                   |
   |       80                                                          |
   +-------------------------------------------------------------------+
```

_Bild 5.3-2: Beispiele für mit IGES transportierte Darstellungen des Systems TECHNOVISION_

---

## Page 125

# 5.4 Integration von CAD/CAM mit PPS

Produktionsplanungs- und -steuerungssysteme sind wie CAD/CAM-Systeme Voraussetzungen, um die Informationsverarbeitung eines Unternehmens hinsichtlich der Aufgabenstellung einer rechnerintegrierten Fabrik realisieren zu können. PPS-Systeme dienen der Ausführung von primär wirtschaftlich-planerischen Funktionen. Dazu können folgende Teilaufgaben gehören [33]:

- Auftragssteuerung und Vertrieb,
- Kalkulation,
- Planung des Primärbedarfs,
- Materialwirtschaft,
- Kapazitätsterminierung,
- Kapazitätsabgleich,
- Auftragsfreigabe,
- Fertigungssteuerung,
- Betriebsdatenerfassung,
- Mengen-, Zeit- und Kostenkontrolle,
- Versandsteuerung und Vertrieb.

Die in PPS-Systemen erforderlichen Grunddaten sind Stücklisten, Arbeitspläne und Betriebsmittel. Mit der Zeichnungserstellung im Rahmen des CAD/CAM-Systems wurden bereits die wesentlichen Informationen zur Definition einer Stückliste festgelegt. Je Bauteil wird ein Teile­satz angelegt. Die Anzahl der Einzelteile pro Baugruppe kann automatisch ermittelt werden. In den meisten Fällen muß die so entstandene Konstruktionsstückliste in eine für PPS anwendbare fertigungsorientierte Stückliste umgeformt werden. Zusätzlich zu den vom CAD/CAM-System erzeugten Stücklisten müssen Angaben wie Durchlaufzeiten, Lieferzeiten, Kosten im PPS-Bereich hinzugefügt werden. Ebenso sind Arbeitspläne und NC-Programme mit beispielsweise Rüst- und Bearbeitungszeiten den Ausgangsinformationen hinzuzufügen. Neben den Grunddaten sind kundenspezifische Auftragsbezogene Daten und fertigungsauftragsbezogene Daten erforderlich. Je nach Auslegung der Systemarchitektur kann der bisher geschilderte Datenfluß vom CAD/CAM-System zum PPS-System auch umgekehrt werden. Die Vielfalt der Realisierungsformen wird zusätzlich noch erhöht durch die Integrationsmöglichkeiten von CAD/CAM-Systemen und PPS-Systemen, Bild 5.4-1. Interessant ist die fünfte Stufe aufgrund der Integration von Datenbanken und Programmi­elementen. Damit kann während des CAD/CAM-Dialogs ein Programmteil aus dem Produktions­planungsbereich aufgerufen werden und umgekehrt. Längerfristig wird dadurch ein Beitrag zur vereinfachten organisatorischen Abwicklung und zur Verbesserung der Entscheidungsqualität geleistet. Auch die niedrigeren Integrationsstufen können bereits zu Erfolgen führen. Die System­konzeption sollte aber jeweils so gewählt werden, daß auch die fünfte Stufe zu einem späteren Zeitpunkt erreichbar ist.

---

## Page 126

# Integrierte technische Datenverarbeitung

```mermaid
flowchart TD
    subgraph first_system [" "]
        DB1(( ))
        CADCAM1[CAD/CAM]
        PPS1[PPS]
        workplace_area([2 Geräte am Arbeitsplatz])
        pc1([[PC]])
        pc2([[PC]])
        
        DB1 --> CADCAM1 --> workplace_area
        workplace_area --> PPS1
        workplace_area -- loop --> pc1
        workplace_area -- loop --> pc2
    end
    
    subgraph second_system [" "]
        DB2(( ))
        CADCAM2[CAD/CAM]
        PPS2[PPS]
        pc3([[PC]])
        pc4([[PC]])
        
        DB2 --> CADCAM2 --> pc3 --> PPS2 --> pc4
    end
    
    subgraph third_system [" "]
        DB3(( ))
        CADCAM3[CAD/CAM]
        mailbox[(Mailbox)]
        PPS3[PPS]
        pc5([[PC]])
        pc6([[PC]])
        
        DB3 --> CADCAM3 --> mailbox --> PPS3 --> pc6
        CADCAM3 --> pc5
    end
    
    subgraph fourth_system [" "]
        CADCAM4[CAD/CAM]
        PPS4[PPS]
        shared_DB[(gem.\nDB)]
        pc7([[PC]])
        pc8([[PC]])
        
        CADCAM4 --> shared_DB --> PPS4
        shared_DB --> pc7
        shared_DB --> pc8
    end
    
    subgraph fifth_system [" "]
        CADCAM5[CAD/CAM]
        PPS5[PPS]
        shared_DB2[(gem.\nDB)]
        pc9([[PC]])
        pc10([[PC]])
        
        CADCAM5 <--> PPS5
        CADCAM5 --> shared_DB2 --> PPS5
        shared_DB2 --> pc9
        shared_DB2 --> pc10
    end
```

**Bild 5.4-1:** Integrationsformen für CAD/CAM mit PPS-Systemen [33]

---

## Page 127

# Auswahl und Einführung von CAD/CAM-Systemen

Auswahl und Einführung von CAD/CAM-Systemen stellen sowohl kleine und mittlere als auch große Firmen vor eine Reihe ungewohnter Aufgaben. Die Entscheidung, sich mit der CAD/CAM-Technologie zu befassen, erfolgt zumeist aufgrund von erwarteten Zeit-, Qualitäts- und Kostenvorteilen sowie durch Integrationsmöglichkeiten von Konstruktion und Fertigung. Die Hemmnisfaktoren für die Einführung von CAD/CAM-Systemen sind: Relativ hohe Kosten für die Systeme, ein mit über 200 Systemen sehr vielfältiges Angebot am Markt, der finanzielle und zeitliche Aufwand für die Auswahl und Planung der Einführung und eventuelle Vorbehalte von Mitarbeitern gegen die unbekannte Technologie. Die Vorgehensweise bei der Auswahl und Einführung von CAD/CAM-Systemen muß deshalb auf die funktionellen Anforderungen, die finanziellen Möglichkeiten und die unternehmensspezifischen Gegebenheiten abgestimmt sein.

Besonders zu beachten sind:

- Unternehmensgröße und -struktur,
- Konstruktionsprozesse und Konstruktionsobjekte,
- Arten von CAD/CAM-Systemen,
- Integrationsanforderungen,
- Wirtschaftlichkeit,
- Ausbildung der Mitarbeiter und
- Risikobereitschaft des Unternehmens.

Obwohl bereits eine Reihe von Möglichkeiten für einen kostengünstigen Einstieg in die CAD/CAM-Technologie besteht, ist die erfolgreiche Realisierung von einer guten Planung der Einführung von CAD/CAM-Systemen abhängig. Die Probleme, die für kleine und mittlere Unternehmen zusätzlich zu bewältigen sind, ergeben sich aus:

- Schwierigkeiten, die Planungsarbeiten finanziell in genügendem Umfang ausstatten zu können,
- fehlender Ausbildung in CAD/CAM-Technologie bei firmeneigenen Planern,
- Schwierigkeiten, Personal für den Planungszeitraum verfügbar zu machen.

---

## Page 128

# Auswahl und Einführung von CAD/CAM-Systemen

Zur Durchführung der Planungsarbeiten können folgende Wege gewählt werden:

- Das Unternehmen führt die Planung selbst durch. Der Vorteil dieser Vorgehensweise liegt in der Unabhängigkeit zur Entscheidung und im großen Lerneffekt für die betroffenen Mitarbeiter. Der Nachteil liegt in dem großen zeitlichen Aufwand, da genügende Kenntnisse der CAD/CAM-Technologie nur durch einen längeren Lernprozeß erworben werden können.

- Das Unternehmen läßt sich von einem Beratungsunternehmen, einem Softwarehaus oder einem Institut beraten. Vorteile dieser Vorgehensweise liegen in der Sachkompetenz und der Erfahrung der Berater. Nachteile ergeben sich dadurch, daß die Firmenangehörigen an dem Entscheidungsprozeß nicht aktiv teilnehmen, daß die Know-how-Entwicklung nicht auf die Anwenderfirma übergeht, daß die vorgeschlagene Planung möglicherweise nicht genügend auf das Unternehmen abgestimmt ist und daß relativ hohe Planungskosten entstehen.

- Das Unternehmen überträgt die Planung der CAD/CAM-Einführung einem Team, das aus Mitarbeitern der Firma und aus Mitarbeitern einer Beratungsinstitution gebildet wird. Die Vorteile ergeben sich aus einer Verknüpfung der Firmensachkompetenz mit der Kompetenz des Beratungsunternehmens. Die Kosten können relativ niedrig gehalten werden, und die Firma ist immer auf der Höhe des aktuellen Informationsstandes, obwohl die Firmenmitglieder die Planungstätigkeiten nicht zu 100% ausführen müssen.

Erfahrungen zeigen, daß sich die letztgenannte Form der Zusammenarbeit als besonders wirkungsvoll erwiesen hat. Einige Aspekte, die bei kleineren und mittleren Firmen besonders beachtet werden müssen, sind:

- die verfügbare Kapitalmenge für ein CAD/CAM-System ist relativ klein,
- nur eine Vorgehensweise mit kleinstem Risiko kann von den Firmen akzeptiert werden,
- der Kapitalrückfluß muß schnell erfolgen.

Eine wichtige Aufgabe kommt den Beratern im Team als Ausbilder der firmenangehörigen Teammitglieder zu. Diese Ausbildung sollte sich auf den Zeitraum vor der Planung, während der Planung und während der Anlaufphase des CAD/CAM-Einsatzes erstrecken. Die Grundausbildung muß zunächst einen Überblick über die CAD/CAM-Technologie verschaffen und Begriffe klären.

---

## Page 129

# Auswahl und Einführung von CAD/CAM-Systemen

Die weiteren Ausbildungsschritte können Erklärungen beim gemeinsamen Besuch von Messen, Ausstellungen und Vorführungen sein.

Die Erfahrung hat gezeigt, daß ein Vorgehen in drei Phasen für die Einführung von CAD/CAM-Systemen sehr vorteilhaft ist: Eine Grobstudie sollte feststellen, ob eine Rationalisierung durch CAD/CAM-Anwendung überhaupt erfolgen kann. Der zweite Planungsschritt zur Auswahl eines geeigneten CAD/CAM-Systems bedarf besonderer Sorgfalt, Bild 6-1. Die dritte Phase umfaßt das praktische Einführen des ausgewählten Systems.

```mermaid
flowchart TD
    A1["Erste Entscheidungsphase"] --> A2["Bildung eines Planungsteams"]
    A2 --> A3["Grobanalyse des Istzustandes"]
    A3 --> A4["Ermittlung der Zielsetzung"]
    A4 --> A5["Ermittlung des Soll-Zustandes"]
    
    A5 --> |"ja"| B1["Definition der Anforderungen"]
    A5 --> |"nein"| A6["Abbruch des Planungsprozesses"]
    
    B1 --> B2["Vorauswahl der CAD/CAM-Systeme"]
    B2 --> B3["Technische Bewertung"]
    B2 --> B4["Wirtschaftliche Bewertung"]
    B3 & B4 --> B5["Auswahl des CAD/CAM-Systems"]
    
    A1 --> B5
```

_Bild 6-1: Vorgehensweise bei der Auswahl von CAD/CAM-Systemen_

---

## Page 130

# Auswahl und Einführung von CAD/CAM-Systemen

Größere Unternehmen haben für Aufgaben der Planung und ständige Anpassung an technologische Entwicklungen häufig Planungsabteilungen aufgebaut. Die Durchführung der Auswahl und die Einführung von CAD/CAM-Systemen kann vollständig durch deren Mitarbeiter durchgeführt werden, wenn genügend Know-how vorhanden und ausreichende Personalkapazität verfügbar ist.

Externe Beratung kann dennoch angebracht sein, um von einer neutralen Stelle zusätzliche Gesichtspunkte zu berücksichtigen. Je nach der Größenordnung des Unternehmens, der Anzahl der zu analysierenden Konstruktionsabteilungen einschließlich ihrer Kommunikation untereinander, der Anforderung an Integration mit der Fertigung und hinsichtlich der Kommunikation zwischen den internen Abteilungen und Lieferanten beziehungsweise Kunden müssen die Planungszeiträume, die Anzahl der in Frage kommenden CAD/CAM-Systeme, die Abstimmung auf eventuell bereits vorhandene Systeme zur Zeichnungserstellung der Arbeitsplanung und NC-Programmierung festgelegt werden. Das zu investierende Volumen rechtfertigt den größeren Aufwand. Bild 6-2 enthält die Schritte zur Analyse des Istzustands. Daraus können Zielsetzungen für die Verbesserung des Istzustands durch Anwendung von CAD/CAM abgeleitet werden.

Allgemeine Zielsetzungen lassen sich wie folgt zusammenfassen:

- Verkürzung der Durchlaufzeiten in Konstruktion und Arbeitsplanung,
- Produktivitätssteigerung in Konstruktion und Arbeitsplanung,
- Reduzierung des Änderungsaufwands,
- Reduzierung des Aufwands für die Informationsbeschaffung,
- Verbesserung des Informationsflusses,
- Erstellen von alternativen Lösungsvarianten,
- Verbesserung der Datenaktualität,
- Reduzierung des Aufwands für die Erstellung von Zusammenstellungs-, Einzelteil- und Schemazeichnungen,
- Verwendung von 3D-Systemen zur Bewegungssimulation, zur Herstellung von Explosionsdarstellungen, von Schnitten durch Bauteile mit anschließender Bemaßung und zur Kollisionsprüfung,
- Verwendung geometrischer Daten für Berechnungsaufgaben,
- Übernahme von geometrischen Daten aus der Konstruktion für die Arbeitsplanung, zur NC-Steuerung und zur Roboterprogrammierung.

Die Liste der Zielsetzungen kann hier nicht vollständig angegeben werden, weil jeweils firmenspezifische Ziele maßgebend sind.

Aufgrund der Vielzahl verfügbarer CAD/CAM-Systeme und aufgrund ihres ständigen Leistungsanstiegs ist die Auswahl eine schwierige Aufgabe. In Bezug...

---

## Page 131

# Auswahl und Einführung von CAD/CAM-Systemen

| Grobanalyse | Feinanalyse |
|-------------|-------------|

```mermaid
flowchart TD
    A1[1 Aufbauorganisation Personalstruktur]
    A2[2 Ablauforganisation Informationsfluß]
    A3[3 Konstruktionsfähigkeiten]
    A4[4 Hilfsmittel]
    A5[5 Datenmenge]
    A6[6 Teilespektrum]
    A7[7 Randbedingungen]

    A1 --> A2
    A2 --> A3
    A3 --> A4
    A4 --> A5
    A5 --> A6
    A6 --> A7
```

*Bild 6-2:  Istaufnahme in Konstruktion und Arbeitsplanung*

Auf die begrenzten finanziellen Möglichkeiten ist die Auswahl des bestgeeigneten Systems von besonderer Bedeutung. Folgende Gruppierung von Auswahlkriterien steht zur Verfügung:

- wirtschaftliche Kriterien,
- strategische Kriterien,
- technische Kriterien,
- ergonomische Kriterien.

---

## Page 132

# Auswahl und Einführung von CAD/CAM-Systemen

Es existieren Checklisten und Eigenschaftskataloge, mit deren Hilfe die technischen Auswahlkriterien verfeinert werden können. So wurde beispielsweise ein Eigenschaftskatalog mit mehr als 600 Eigenschaften erarbeitet, dessen Grundstruktur in Bild 6-3 dargestellt ist. Die Auswahl der tatsächlich überprüften Eigenschaften hängt vom Anwendungsfall ab.

```mermaid
flowchart TB
    A[Hardware]
    B[Rechner]
    C[Speicherperipherie]
    D[Grafisch interaktiver Arbeitsplatz]
    E[Eingabegeräte]
    F[Ausgabegeräte]
    A --> B
    A --> C
    A --> D
    A --> E
    A --> F
    
    G[Software]
    H[Systemsoftware]
    I[2D-Geometriesoftware]
    J[3D-Geometriesoftware]
    K[Anwendersoftware]
    L[Grafische Programmiersprache]
    M[Datenbanksystem]
    G --> H
    G --> L
    G --> M
    H --> I
    H --> J
    H --> K
```

_Bild 6-3: Gliederung eines Eigenschaftskatalogs für CAD/CAM [35]_

Wirtschaftliche Kriterien können das vollständige und am Anfang verfügbare Investitionskapital beziehungsweise die maximalen Mietkosten und den Kapitalrückfluß einschließen.

Strategische Kriterien sind die langfristige Abhängigkeit von einem CAD/CAM-Systemanbieter, das Risiko der raschen Veralterung des zu erwerbenden CAD/CAM-Systems, die Anwendungsmöglichkeit von Rechnern für andere technische Aufgaben sowie längerfristige Integrationsmaßnahmen.

---

## Page 133

# Auswahl und Einführung von CAD/CAM-Systemen

Die wichtigsten technischen Auswahlkriterien sind die Ausführbarkeit der Aufgabe, die Anzahl der erforderlichen Arbeitsstationen, die Qualität des grafischen Sichtgeräts, der Rechnertyp, die Rechnergröße, die Art und Eigenschaft der Peripheriegeräte sowie die erforderlichen Kriterien für CAD/CAM-Software und Hardware-Schnittstellen, die Verfügbarkeit analytisch beschreibbarer und analytisch nicht beschreibbarer geometrischer Elemente, die Definition von Symbolen, Bemaßungsfunktionen, Schraffurmöglichkeiten, geometrische Berechnungen und Variantenkonstruktion. Andere Faktoren können die Kompatibilität des CAD/CAM-Systems mit vorhandenen Rechnern oder mit Anwendern betreffen.

```mermaid
graph TD
    A[CAD/CAM] --> B[CAD/CAM über DFÜ]
    A --> C[CAD/CAM außer Haus]
    A --> D[CAD/CAM im Haus]
    B --> E[Kaufen der CAD/CAM-Arbeitsplätze]
    B --> F[Mieten der CAD/CAM-Arbeitsplätze]
    C --> G[Kaufen des CAD/CAM-Systems]
    C --> H[Mieten des CAD/CAM-Systems]
    D --> I[CAD/CAM-Systemkomponenten]
    D --> J[Schlüsselfertiges CAD/CAM-System]
    I --> K[Rechner]
    I --> L[Nutzung vorhandener Rechner]
    I --> M[Neuer Rechner]
    K --> N[Arbeitsplatzkomponenten]
    N --> O[Schlüsselfertiger Arbeitsplatz]
    O --> P[Schlüsselfertige CAD/CAM-Software]
    O --> Q[Anwendungssoftware]
```

*Bild 6-4: Einstiegsmöglichkeiten in CAD/CAM[34]*

123

---

## Page 134

# Auswahl und Einführung von CAD/CAM-Systemen

programmen betreffen. Die Frage nach Schnittstellen für Programmerweiterungen gehört zu den wichtigsten Bewertungsmerkmalen bei CAD/CAM-Systemen. Eine Übersicht über technische Nutzungsarten von CAD/CAM-Systemen enthält Bild 6-4.

Ergonomische Kriterien richten sich auf die Handhabung eines CAD/CAM-Systems hinsichtlich der Gerätetechnik und der Dialogführung, insgesamt auf die Benutzerfreundlichkeit eines CAD/CAM-Systems.

Die Planungsarbeiten für die Einführung eines ausgewählten CAD/CAM-Systems können direkt nach der Investitionsentscheidung, müssen aber in jedem Fall vor der Installation des Systems vorgenommen werden. Folgende Planungsarbeiten sind erforderlich:

- Planung der Installation,
- Personalplanung,
- Planung der Schulung und Einarbeitung, Bild 6-5,
- Planung der Pilotphase,
- Planung der produktiven Anwendung.

Wirtschaftlichkeitsabschätzungen für die Anwendung von CAD/CAM-Systemen lassen sich mit statischen und dynamischen Verfahren durchführen. Welches Vorgehen bevorzugt wird, ist firmenabhängig. Weil derartige Schätzungen jeweils auf einer größeren Anzahl von Annahmen beruhen, sollte der Aufwand für die Wirtschaftlichkeitsabschätzung in Grenzen gehalten werden. Zunehmend werden die sogenannten nicht qualifizierbaren Vorteile bewertet und in Wirtschaftlichkeitsüberlegungen einbezogen.

---

## Page 135

# Auswahl und Einführung von CAD/CAM-Systemen

```mermaid
graph TB
    A(SCHULUNGSMÖGLICHKEITEN) -->|intern| B
    A -->|extern| C
    B -->|-Interne Fachkräfte| D
    B -->|-Externe Fachkräfte| E
    B -->|-Selbststudium| F
    C -->|-Institutionen| G
    C -->|-CAD/CAM Hersteller| H
    C -->|-Beratungsunternehmen| I
    
    J(CAD/CAM-SCHULUNGSMASSNAHMEN)
    J -->|Einführung in CAD/CAM| K
    J -->|System-Schulung| L
    J -->|Weiterbildung| M

    K -->|Konstrukteure<br/>Technische Zeichner<br/>NC-Programmierer<br/>System-Operatoren<br/>Anwender-Programmierer| N
    N -->|Manager| O
    
    L -->|-Anwender-Programmierer<br/>-System-Operateure| P

    M -->|Anwender<br/>Konstrukteure<br/>Technische Zeichner<br/>NC-Programmierer| Q
    Q -->|Manager| R
```

**Bild 6-5: CAD/CAM-Schulungsmaßnahmen [36]**

Entwicklung und Anpassung von Schulungsprogrammen

---

[Scanned by Jonny Oddene for Sintran Data © 2024]

Page: 125

---

## Page 136

# Auswahl und Einführung von CAD/CAM-Systemen

[Page is intentionally left blank]

---

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 137

# Entwicklungstendenzen der CAD/CAM-Technologie

Die Weiterentwicklung der CAD/CAM-Technik ist durch das Streben nach verbesserter Anwendbarkeit und erhöhter Wirtschaftlichkeit geprägt. Maßnahmen zur Erhöhung der Flexibilität, Integrationsfähigkeit und Erweiterbarkeit führen zu Weiterentwicklungen, von denen hier einige wesentliche vorgestellt werden [38].

## Produktmodelle und Methodenbanken

Geometrieinformationen zur Zeichnungserstellung und dreidimensionalen geometrischen Modellierung werden in einer dafür geeigneten Datenbasis abgelegt. Im Zuge einer integrierten Datenverarbeitung greifen nachfolgende Prozesse wie beispielsweise die NC-Programmierung oder Programme zur Bewegungssimulation auf das Geometriemodell als Eingangsinformation zurück.

Geometrische Modelle sind vielfach bereits so ausgelegt, daß sie zusätzlich zu geometrischen und topologischen Informationen auch technologische Daten wie Oberflächengüte oder Wärmebehandlungsvorgaben enthalten können. Außerdem kann die Geometrie meist auch mit anderen aufgabenbezogenen Daten und organisatorischen Angaben in Form von Ident- und Klassifizierungsnummern versehen werden. Diese für die Weiterverarbeitung geometrischer Modelle notwendige Informationsmenge stößt an ihre Grenzen, wenn im Rahmen von CIM weitergehende Integrationsanforderungen gestellt werden. Erforderlich sind Produktmodelle, worunter alle Informationen in einer Fabrik zu verstehen sind, die in Zusammenhang mit dem betreffenden Produkt benötigt werden. Dazu gehört das geometrische Modell als Bestandteil, darüber hinaus können beispielsweise Bestelldaten, Konstruktionsdaten, Arbeitspläne und NC-Daten wie auch Qualitätssicherungsangaben und Versandpapiere gehören. Die Aufzählung kann hier nicht vollständig sein, weil die Anteile der Produktmodelle jeweils abhängig sind von den betrieblichen Informationsflüssen, dem Produkt selbst und den Fertigungsgegebenheiten. Daher muß für jedes Produkt ein spezifisches Produktmodell angewendet werden. Um zu softwaretechnischen Lösungen zu kommen, muß eine Systematik entwickelt werden, mit der eine Vielzahl spezifischer Produktmodelle beschrieben und verarbeitet werden kann. *Bild 7-1* gibt ein offenes Konzept für die Darstellung von Produktmodellen an, das den jeweiligen Anforderungen anzupassen ist.

Betrachtet man den aus der allgemeinen Darstellung abgeleiteten konstruktiven Aspekt der Variantenkonstruktion, so wird beispielhaft die Anwendungsmöglichkeit von Produktmodellen gezeigt. Dazu wird in *Bild 7-2* die Geometrie in

[The document continues, but the scan ends here.]

---

## Page 138

# Entwicklungstendenzen der CAD/CAM-Technologie

einer Informationsschicht gehalten und die darauf arbeitenden Variationsregeln in einer anderen. Bei Parametereingabe führt die Verknüpfung der Informationen zu der gewünschten Variante.

```mermaid
graph TD
    A[Teilereferenzen und Informationsreferenzen Zusammenbau/Funktionalität] -->|Baugruppe| B[Bauplan]
    B --> C[Teil 'C']
    C --> D[Firmendaten]
    A --> E[Teil 'B']
    E --> F[NC-Steuerung]
    A --> G[Teil 'A']
    B --> H[Attribute]
    E --> I[Statistik]
    G --> J[Ersatzmodell]
    E --> K[Arbeitspläne]
    E --> L[Produkthistorie]
    E --> M[Varianten-Regeln]
    E --> N[Regeln]
    G --> O[Geometrie]
    G --> P[Attribute]
    G --> Q[Hybride -2D -3D]
    P --> R[Geometrie]
    subgraph S[System-Organisationsschichten Informations-Methodenreferenzen]
        direction TB
        T[Produktmodell-Informationsschichten Informations-Verbindungsschichten]
    end
```

**Bild 7-1: Erweiterungsfähiges Produktmodellkonzept[38]**

In Analogie zur Entwicklung von Produktmodellen als Erweiterung datenorientierter Integrationsmöglichkeiten sind die Arbeiten an Methodenbanken zu sehen, die eine Flexibilisierung von Programmstrukturen zum Ziel haben. Als Methoden werden vom Rechner ausführbare Programme angesehen. Darunter können sowohl Unterprogramme als auch vollständige CAD/CAM-Systeme verstanden werden. Im allgemeinen wird man jedoch Methoden mit dem Begriff der Funktion in Verbindung bringen. In rechnerunterstützten Konstruktions- und Arbeitsplanungsprozessen sind Grundfunktionen für die Realisierung von Anwendungsfunktionen erforderlich. Am Beispiel des morphologischen Ka-

---

## Page 139

# Entwicklungstendenzen der CAD/CAM-Technologie

```mermaid
flowchart TB
    A(Parameter-\nEingabe) --> B(( ))
    B --> C(PM)
    B --> D(SG)
    B --> E(SV)
    B --> F(VaR_L = Fak)
    B --> G(L_1 = Fak × L_0)
    F -.-> J(geometrische \nInformationsschicht)
    C --> H(Varianten-\nInformationsschicht)
    D -.-> J
    J --> K(( ))
    L_0 & L_1 --> K

    subgraph Info[""]
        L_0[L_0] --> Grundentwurf
        L_1[L_1] --> Folgeentwürfe
    end
```

**PM**: Produktmodell - Einzelteil  
**SG**: Schicht Geometrie  
**SV**: Schicht Varianz  

**Fak =** L₁/L₀ (Invariante) 

Bild 7-2: Dimensionsvariation von Bauteilen mit Produktmodellen [38]

---

## Page 140

# Entwicklungstendenzen der CAD/CAM-Technologie

stens kann die Idee der Methodenbank verdeutlicht werden. In Bild 7-3 ist für das rechnerunterstützte Konstruieren die in jeder Schicht eines Systems verfügbare Anzahl von Methoden aufgeführt. Für die Bearbeitung einer Aufgabe muß eine Programmkette erzeugt werden, die der Aufgabenlösung optimal angepaßt ist. Über Schnittstellen müssen die hierarchisch zusammenwirkenden Methoden miteinander verbunden werden. Für jede Funktion wird eine Funktionslösung ausgewählt und mit den anderen Funktionslösungen zu einem Gesamtsystem zusammengefaßt.

```mermaid
flowchart TB
    Funct[Funktions­erfüllung]

    subgraph Benutzer
        direction TB
        BenutzerSchnittstelle[benutzerorientierte Schnittstelle]
        DM[Dialogmethoden]
        D1[alphanumerisch]
        D2[graphisch]
        D3[Berühren]
        D4[Blicken]
        D5[Handeingabe]
    end

    subgraph Konstruktion
        direction TB
        KonstruktionSchnittstelle[konstruktionsorientierte Schnittstelle]
        KM[Konstruktionsmethoden]
        K1[Neu­konstruk­tion]
        K2[Anpassungs­konstruk­tion]
        K3[Varianten­konstruk­tion]
    end
    
    subgraph Geometrie
        direction TB
        GeometrieSchnittstelle[geometrieorientierte Schnittstelle]
        GM[Geometriemodelliermethoden]
        G1[Durchdringung]
        G2[Kinematik]
        G3[Kontakt­beschreibung]
        G4[Doppel­punk]
        G5[Drehen]
        G6[Ziehen]
        G7[Kleben]
        G8[Verrunden]
    end

    subgraph Speicherung
        direction TB
        SpeicherungSchnittstelle[speicherungsorientierte Schnittstelle]
        SM[Speichermethoden]
        S1[lineare Strukturen]
        S2[nichtlineare Strukturen]
        S3[Netzwerk­strukturen]
        S4[relationale Strukturen]
    end

    Funct --- BenutzerSchnittstelle
    BenutzerSchnittstelle --> DM
    DM --> D1
    DM --> D2
    DM --> D3
    DM --> D4
    DM --> D5

    Funct --- KonstruktionSchnittstelle
    KonstruktionSchnittstelle --> KM
    KM --> K1
    KM --> K2
    KM --> K3

    Funct --- GeometrieSchnittstelle
    GeometrieSchnittstelle --> GM
    GM --> G1
    GM --> G2
    GM --> G3
    GM --> G4
    GM --> G5
    GM --> G6
    GM --> G7
    GM --> G8

    Funct --- SpeicherungSchnittstelle
    SpeicherungSchnittstelle --> SM
    SM --> S1
    SM --> S2
    SM --> S3
    SM --> S4
```

*Bild 7-3: Morphologischer Kasten für CAD/CAM-Methoden [38]*

130

---

## Page 141

# Entwicklungstendenzen der CAD/CAM-Technologie

Die Wirkungsweise einer geometrischen Methodenbank ist Bild 7-4 zu entnehmen. Die in die Methodenbank eingebrachten Methoden müssen Informationen über die damit ausführbaren Funktionen und die zur Ausführung erforderlichen Randbedingungen enthalten. Diese Informationen sollten in einem Dialog abfragbar, aber auch im automatisch arbeitenden System verfügbar sein. Die Ablaufsteuerung hat die Aufgabe, die jeweils vom Anwendungssystem aufgerufene Funktion zu suchen und die Kopplung mit den dazu erforderlichen Produktmodelldaten vorzunehmen. Die mit Methodenbanken erzielbaren Vorteile sind die Auswahlmöglichkeit von Methoden, die Möglichkeit zur Prüfung von Methoden sowie die Erleichterung der Konvertierung von Daten zwischen unterschiedlichen Methoden. Außerdem können Methodenbanken als Systemarchitektur für die Entwicklung von Anwendungssystemen dienen.

```mermaid
graph TD
    A[Konstrukteure] -->|Steuerprogramm<br>CAD-System| B[Systembetreuer<br>Methoden- und Datenbankverwalter]
    B --> C[Kontruktionslogikprogramme]
    B --> D[Dienstleistungsprogramme]
    C --> E[Ablaufsteuerung<br>Geometrisches Methoden- und Modellbanksystem]
    D --> E
    E --> F[Methoden-verwaltungssystem]
    E --> G[Daten-verwaltungssystem]
    F -->|Programme<br>Verarbeitungs-methoden für:<br>Linemodelle,<br>Flächenmodelle,<br>Volumenmodelle,<br>hybride Modelle<br>mit gemeinsamen Basisroutinen| H[Programme]
    G -->|Daten<br>Informationen über die<br>Methoden und Modelltypen| I[Daten]
    G -->|Daten<br>rechnerinterne<br>Darstellungen,<br>Anwenderdaten| J[Daten]
```

*Bild 7-4: Konzept einer geometrischen Methoden- und Modellbank [38]*

---

## Page 142

# Entwicklungstendenzen der CAD/CAM-Technologie

```mermaid
graph TD
    Y_WS1["Y-WS"]
    AX_WS1["AX-WS"]
    subgraph sub1 ["NEUTRALE KOMMANDOS, KOMMENTARE, TEXTE, GRAF.INFO."]
        VIRT_MODEL_SYS_A_1["VIRTUELLES MODELLEIRSYSTEM"]
        KOMMUNIK_TEIL_1["KOMMUNIK.- TEIL"]
        INTER_PRETER_1["INTERPRETER"]
        VIRT_MODEL_SYS_A_1 --> KOMMUNIK_TEIL_1
        VIRT_MODEL_SYS_A_1 --> INTER_PRETER_1
    end
    AX_WS2["AX-WS"]
    Y_WS2["Y-WS"]
    subgraph sub2 ["NEUTRALE KOMMANDOS, KOMMENTARE, TEXTE, GRAF.INFO."]
        VIRT_MODEL_SYS_B_1["VIRTUELLES MODELLEIRSYSTEM"]
        INTER_PRETER_2["INTERPRETER"]
        KOMMUNIK_TEIL_2["KOMMUNIK.- TEIL"]
        VIRT_MODEL_SYS_B_1 --> INTER_PRETER_2
        VIRT_MODEL_SYS_B_1 --> KOMMUNIK_TEIL_2
    end
    Y_WS1 --> sub1
    AX_WS1 --> sub1
    sub1 --> RID_A["RID A"]
    RID_A --> SUB3("MODELLIERSYSTEM A")
    MOD_SYS_A_IGES_VDAFS --> RID_A
    SUB3 --> TRANSLATOR_A_NR_ID["TRANSLATOR A/NRID"]
    TRANSLATOR_A_NR_ID --> DISPATCHER_A["DISPATCHER"]
    DISPATCHER_A --> NRID_A["NRID"]
    NRID_A --> CONVERTER_A["CONVERTER NRID/NRED"]
    CONVERTER_A --> NRED["NRED"]
    
    Y_WS2 --> sub2
    AX_WS2 --> sub2
    sub2 --> RID_B["RID B"]
    RID_B --> SUB4("MODELLIERSYSTEM B")
    MOD_SYS_B_IGES_VDAFS --> RID_B
    SUB4 --> TRANSLATOR_B_NR_ID["TRANSLATOR B/NRID"]
    TRANSLATOR_B_NR_ID --> DISPATCHER_B["DISPATCHER"]
    DISPATCHER_B --> NRID_B["NRID"]
    NRID_B --> CONVERTER_B["CONVERTER NRID/NRED"]
    CONVERTER_B --> NRED
    
    NRID_A --> "NEUTRALE MODELLDATEN" --> NRID_B
    
    MOD_SYS_A_IGES_VDAFS["IGES/VDAFS"]
    MOD_SYS_B_IGES_VDAFS["IGES/VDAFS"]
    
    PROZ_MODEL_INFO["PROZEDURALE MODELLINFORMATION IN NEUTRALEM FORMAT"]
    MOD_SYS_A_IGES_VDAFS --> PROZ_MODEL_INFO
    MOD_SYS_B_IGES_VDAFS --> PROZ_MODEL_INFO
```

**Bild 7-5**: Konzept eines Kommunikationssystems zwischen geometrischen Modellierern [39]
132

---

## Page 143

# Entwicklungstendenzen der CAD/CAM-Technologie

## Kommunikation zwischen geometrischen Modellierern

In den rechnerunterstützten Produktionsprozessen erfolgt die Kommunikation mit Hilfe von Daten und rechnerinternen Modellen. Für viele Anwendungsgebiete ist ein neutraler Informationsaustausch über ein Rechnernetz erst dann sinnvoll möglich, wenn auch der Zugriff auf fremde Informationen und deren Weiterverarbeitung unabhängig vom Rechnerstandort und den geltenden Systemumgebungen erfolgen kann. Diese Problematik ergibt sich auch im Bereich der Geometrieverarbeitung, für die eine Kommunikation über ein Rechnernetz nur durch Bereitstellung neutraler Schnittstellen ermöglicht werden kann. Für die Erprobung lokaler, entfernter und verteilter Modellierung in Netzwerken bietet sich das Deutsche Forschungsnetz (DFN) an. Dieses hat eine Kommunikation zwischen Rechnersystemen zum Ziel und will damit den Anwendern Zugang zu Anwendungssoftware und anderen Ressourcen auf heterogenen Rechnersystemen erschließen. Bild 7-5 stellt ein Konzept für die Kommunikation zwischen geometrischen Modellierern über das DFN dar.

## Handskizzeneingabe und Rekonstruktionstechnik

Eine dem Konstrukteur angepaßte und heute fast ausschließlich angewandte Möglichkeit der Eingabe erfolgt über die Menütechnik. Die einfachste Eingabe besteht aus Parametern für die automatische Generierung von Varianten.

Die Möglichkeiten der Handskizzenverarbeitung können dem Konstrukteur künftig die Eingabe erleichtern. Die Linienelemente werden dabei automatisch digitalisiert, vektorisiert und auf ihre geometrische Form untersucht. Das Programmsystem gibt dann die gefundene geometrische Form exakt aus. Der Eingabevorgang enthält zwar auch quantitative Elemente, aber es kann keine Eingabe genauer, zahlenmäßig exakter Werte erfolgen. In Entwicklung sind deshalb auch Methoden, die eine Handskizzenverarbeitung für die Bemaßung zulassen. Damit können dann auf sehr einfache Weise saubere, maßgenaue Zeichnungen erstellt werden.

Die Rekonstruktionstechnik ist ein Verfahren zur automatischen Generierung von 3D-Draht-Flächen- und -Volumen-Modellen, wobei von einer rißweisen Darstellung der Bauteile ausgegangen wird. Bei einer Verknüpfung dieser Technik mit der Handskizzeneingabe wird dem Konstrukteur ein Mittel an die Hand gegeben, exakte dreidimensionale, rechnerinterne Modelle zu erzeugen, ohne dabei die für ihn übliche Arbeitstechnik in Rissen verlassen zu müssen, Bild 7-6. In zukünftigen CAD/CAM-Systemen werden verschiedene Eingabeformen wahlweise verfügbar und mit geometrischen Modellierern und Konstruktionslogik-Programmen verarbeitbar sein.

---

## Page 144

# Entwicklungstendenzen der CAD/CAM-Technologie

```
 ________________________________________________________
|  ________________________________________________      |
| |                   |           |          |         | |
| |                   |           |          |         | |
| |        1          |    2      |   3      |   4     | |
| |___________________|___________|__________|_________| |
|________________________________________________________|
```

_Bild 7-6: Handskizzeneingabe und Rekonstruktionstechnik [40]_

---

## Page 145

# Entwicklungstendenzen der CAD/CAM-Technologie

## Expertensysteme

Bisherige Anwenderbausteine sind in Form deterministischer Programme mit Programmiersprachen wie FORTRAN entwickelt worden. Um die in Konstruktion und Arbeitsplanung infolge angesammelten Know-hows nicht deterministisch durchgeführten Arbeiten auch rechnerunterstützt ausführen zu können, werden wissensbasierte Systeme entwickelt. Diese sogenannten Expertensysteme können außer mit Algorithmen auch mit empirischen Daten und Regeln arbeiten, die dem Erfahrungsschatz von Konstrukteuren und Arbeitsplanern entsprechen.

```mermaid
flowchart TD
    A( ) --> B[Benutzerschnittstelle]
    B --> C[Erklärung\ndes\nLösungswegs]
    B --> D[Problemlösungs-\ndialog]
    B --> E[Erweiterung\nder\nWissensbasis]
    F(Geometrie-\nmethoden-\nbank) --> G[Problemlösungskomponente]
    G --> H[Analyse\nAuswahl\nRegelinterpretation]
    I(Daten-\nbank) --> G
    G --> B
    J[Wissensbasis]
    J --> K[Konstruktionswissen]
    K --> L[Regeln\nStrategien\nHypothesen]
    J --> M[Metawissen]
    J --> N[Werkzeugmaschinenwissen]
    N --> O[objektbezogen\nrelationsbezogen]
```

*Bild 7-7: Grobkonzept eines geplanten Expertensystems [38]*

---

## Page 146

# Entwicklungstendenzen der CAD/CAM-Technologie

Mit ihnen kann auf der Basis von in Fakten und Regeln abgespeichertem Wissen, gesteuert durch einen Dialog, mit automatischen Schlußfolgerungen des Systems gearbeitet werden. Das abgespeicherte Wissen ist Expertenwissen, das in dem System auch über einen längeren Anwendungszeitraum angelernt werden kann. Expertensysteme können mit einem sogenannten Erklärungsmodule versehen sein, mit dem die vorgeschlagenen Lösungen erläutert werden. Dadurch entsteht eine neue Kommunikationsmöglichkeit des Konstrukteurs mit einem um Expertensystemkomponenten erweiterten CAD/CAM-System.

Die Erklärungskomponente eines rechnerunterstützten Konstruktionssystems könnte sogar dazu verwendet werden, das Konstruieren in einer neuen Form zu lehren. Expertensysteme für das Konstruieren werden, aufgrund des Erstellungsaufwandes und um Erfahrungen sammeln zu können, zunächst Produktspezifisch zu erstellen sein. Die erforderlichen Grundkomponenten der Geometrieverarbeitung und der Konstruktionslogiken müssen dabei berücksichtigt werden, _Bild 7-7_. Ein System könnte den Konstrukteur speziell für die Konzeptphase unterstützen und ihm das Durchspielen verschiedener Entwürfe ermöglichen. Aufgrund einer möglichst einfach und wenig aufwendig gehaltenen Beschreibung der Konstruktionsaufgabe und eines Lösungsprinzips soll das System dem Konstrukteur als Ergebnis einen Konzeptentwurf liefern, wie er beispielhaft für ein Fertigungssystem in _Bild 7-8_ dargestellt ist.

```
    ___________
   |           |
   |           |
   |___________|
    \         /
     \_______/
      |     |
   ___|_____|___
  |             |
  |             |
  |_____________|
```

_Bild 7-8:_ Konzeptentwurf für ein Fertigungssystem

136

---

## Page 147

# Entwicklungstendenzen der CAD/CAM-Technologie

```mermaid
flowchart TB
    A(Konventionelle Konstruktion) --- B(Rechnerunterstützte Konstruktion)
    B(Mensch - Maschine<br>Maschine - Maschine)
    B --- C[o Dialogtechniken<br>o Arbeitsteilung<br>o Mensch - Maschine<br>o Systemkopplung]
    A(Mensch - Mensch)
    A --- D[o Erfahrungsaustausch<br>o Teamarbeit<br>o Gruppendynamische Effekte]
    E(Konstruktionsprozeß)
    E --- F[o Konstruktionsmethoden<br>o Logische Arbeitsfolge<br>o Arbeitsschritte]
    F --- G(Konstruktions-<br>ablauf) --- H(CAD - Prozeß)
    H --- I[o CAD - Arbeitstechniken<br>o Anwendungsprogramme<br>o CAD - Dialog]
    J(Konventionelle Informationssysteme)
    J --- K[o Normungswesen<br>o Recherchen<br>o Systematische<br>Aufbereitung von<br>Erfahrungswissen]
    L --- M(Informations-<br>potential)
    M --- N(Rechnerunterstützte Informationssysteme)
    N --- O[o Makrobibliotheken<br>o Datenbanksysteme<br>o Expertensysteme]
```

*Bild 7-9: Vergleich konventioneller und rechnerunterstützter Konstruktion [41]*

---

## Page 148

# Entwicklungstendenzen der CAD/CAM-Technologie

## CAD/CAM-Methodik

Die rechnerunterstützte Konstruktion wird gegenüber dem konventionellen Vorgang in den Bereichen Kommunikation, Konstruktionsablauf und Informationen erhebliche Veränderungen hervorrufen, die vorwiegend durch die Eigenschaften und das Leistungsspektrum der eingesetzten CAD/CAM-Systeme geprägt sind, Bild 7-9. Eine auf CAD/CAM basierende Methodik befindet sich in Entwicklung. Ihr liegt eine Abbildung konventioneller Arbeitstechniken auf eine rechnerunterstützte Vorgehensweise zugrunde, wobei diese von bestimmten CAD/CAM-Systemen weitgehend unabhängig und somit allgemeingültig sein muß, Bild 7-10. Neben den direkt abbildbaren Tätigkeiten ist durch die Methodik auch der in Zukunft nur konventionell ausführbare Anteil genauso zu berücksichtigen wie die zusätzlichen Möglichkeiten bei Rechnerunterstützung. Zielrichtung dieser Entwicklung ist es, die beim Stand der Technik noch erforderlichen Anpassungen des Konstruktions- und Arbeitsplanungsgeschehens an CAD/CAM-Systemen mittelfristig dahingehend zu wandeln, daß die für Konstruktion und Arbeitsplanung erforderlichen Unterstützungen leichter integrierbar sind und die Hilfsmittel den konstruktiv und arbeitsplanerisch bedingten Anforderungen noch besser genügen.

```
 ____________________________
| Konstruktions-  | Arbeitsplanungs- |
| methodik        | methodik         |
|_________________|__________________|
|                                         |
|        Konventionelle Anteile           |
|_____________________________|
|XXXXXXXXXXXXXXXXXXXXXXXXXXXXX|
|  Rechnerunterstützte Anteile |
|XXXXXXXXXXXXXXXXXXXXXXXXXXXXX|
|_____________________________|
| Zusätzliche Möglichkeiten durch   |
| Rechnerunterstützung                   |
|_____________________________|
| CAD/CAM - Methodik                   |
|_____________________________|
```

*Bild 7-10: Wirkungsbereich der CAD/CAM-Methodik[41]*

138

---

## Page 149

# Hardwareentwicklungen

Neben der Vielzahl softwareorientierter Entwicklungen müssen auch die Weiter- und Neuentwicklungen im Bereich der Hardware beachtet werden. Ein genereller Leistungsanstieg bezogen auf Rechengeschwindigkeit und Speicherkapazität kann prognostiziert werden. Rechengeschwindigkeiten bei Minirechnern von 4 und mehr MIPS (Millionen Instruktionen pro Sekunde) sind bereits in Entwicklung. Zusätzliche Prozessoren für Gleitkommarechnung, grafische Darstellung und grafische Manipulationen werden die Rechnerleistung von Universalrechnern noch erhöhen. Bei Hauptspeichern werden ständig höhere Packungsdichten erreicht. Für periphere Speicher werden sich neben den herkömmlichen Magnetspeichern auch optische Speicher durchsetzen. Eine Entwicklung, die der Grundlagenforschung zugeordnet werden kann, sind Maßnahmen zur Beschleunigung der Geometrieverarbeitung. Hier sind Bestrebungen vorhanden, anstelle der bisher üblichen sequentiellen Verarbeitung, mit parallel verarbeitenden Prozessen eine höhere Geschwindigkeit bei der Generierung rechnerinterner Darstellungen zu erzielen. Für eine beschleunigte Ausgabe sind Grundlagenergebnisse bereits vorhanden. Das Konzept einer sogenannten Geometriemaschine, die aus mehreren parallel arbeitenden Mikroprozessoren besteht und über einen Steuerrechner mit Aufgaben beaufschlagt wird, zeigt Bild 7-11.

```mermaid
graph LR
    A[Zentralrechner] --> B[globale RID]
    A --> C[Konstruktions- programm]
    A --> D[Interface- Prozessor]
    D --> E[lokaler Speicher]
    D --> F[Prozessor1]
    
    F --> G[lokaler Speicher]
    F --> H[Prozessor_n]
    
    H --> I[lokaler Speicher]
    I --> J[Speicher für lokale RID]

    M[3D Speicher- system] --> N[Grafik-Hardware]
    N --> O[Grafischer Arbeitsplatz]

    P[VLIS für Geometrie-Ein-/Ausgabe]
    Q[VLIS z.B. für Schnittpunkt- berechnung Gerade/Gerade]
    R[VLIS z.B. für Schnittpunkt- berechnung Gerade/Kreis]

    F --> P
    F --> Q
    F --> R

    P --> S[z.B. Digitalisierer, Plotter,...]
    Q --> S
    R --> S
```

*Bild 7-11: Konzept einer parallel arbeitenden Geometriemaschine [38]*

139

---

## Page 150

# Entwicklungstendenzen der CAD/CAM-Technologie

## Rechnerintegrierte Fabrik - CIM

Der Begriff Computer Integrated Manufacturing (CIM) umfaßt die Kombination von Hardware, Software, Datenbanken und Kommunikationssystemen für eine rechnerintegrierte Fabrik, Bild 7-12. Ziele einer solchen Kombination sind: 

- die automatische Fertigung eines variablen Produktionsprogramms,
- die kontinuierliche Optimierung der Fertigungssteuerung und Ablaufplanung,
- die direkte Regelung des Materialflusses und der Bearbeitungsoperationen sowie die dynamische Bereitstellung, Koordination und Zuweisung aller zu disponierenden Fertigungsmittel wie beispielsweise von Materialien, Werkzeugen und Werkzeugmaschinen sowie von Transport-, Spann- und Prüfmitteln.

Daß sich dieses Ziel nur durch den Einsatz geeigneter Rechnersysteme erreichen läßt, erscheint aufgrund der Komplexität und der zu verwaltenden Datenfülle einsichtig. Für jeden einzelnen Bereich wird sich dabei die Entwicklung sowohl von intelligenten Maschinen als auch von unterstützenden Expertensystemen als unumgänglich erweisen. Um das Zusammenwirken der Komponenten eines Betriebs zu verbessern, ist die Informationstechnik weiterzuentwickeln. Wichtigste Voraussetzung dabei ist die Existenz einer Datenstruktur, die einerseits eine produktbezogene Speicherung aller aus den verschiedensten Bereichen stammenden Produktdaten zuläßt und andererseits einen hinreichend schnellen Datenzugriff gewährleistet. Unter diesem Blickwinkel ist das Produktmodell, wie es für das Gebiet der rechnerunterstützten Konstruktion und Arbeitsplanung vorgestellt wurde, als notwendiger und entwicklungsfähiger Ansatz zu betrachten.

Ein wesentliches Merkmal zukünftiger rechnerintegrierter Fabrikstrukturen wird die Vernetzung von Rechnern und Steuerungen sein. Zur Reduzierung des großen Kostenaufwands für Verkabelung, Hardware-Schnittstellen sowie Software- und Personalaufwand wurde von der Fa. General Motors 1980 die sogenannte „MAP Task Force“ gebildet. MAP steht für Manufacturing Automation Protocol. Als Richtlinie für die Entwicklung von MAP gilt:

- Verwendbarkeit unterschiedlicher physikalischer Medien,
- Beteiligung möglichst vieler Hersteller,
- Verwendung möglichst vieler vorhandener Standards.

MAP basiert auf einem Kommunikationsstandard von ISO (International Standardization Organization) mit dem Namen OSI-Referenzmodell. OSI heißt Open Systems Interconnection. Die damit bildbaren Schichten können von der

---

## Page 151

# Entwicklungstendenzen der CAD/CAM-Technologie

Die Verfügbarkeit von Produktmodellen in Datenbanken, deren Informationen durch Rechnernetze in jeden relevanten Prozeß des Betriebes einbezogen werden können, die Verknüpfung des technischen mit dem administrativen Datenfluß sind erforderlich, um die Konzepte in reale Systeme umzusetzen.

```mermaid
flowchart TD
    A[Rechnerintegrierte automatisierte Fabrik CIM - Struktur]
    A --> B[rechnerunterstützte]
    B --> C[Konstuktion] --> CAD[CAD]
    B --> D[Arbeitsplanung] --> CAP[CAP]
    B --> E[Fertigung] --> CAM[CAM]
    B --> F[Qualitätssicherung] --> CAQ[CAQ]
    B --> G[Serviceplanung] --> CAS[CAS]
    
    CAM --> H[AUTOMATISIERTES FERTIGUNGSSYSTEM]
    H --> I[Bearbeitung]
    H --> J[Montage]
    H --> K[Transport]
    H --> L[Messen]
    H --> M[Lager]
    H --> N[Hilfsfunktionen]
    
    H --> O[Einzweck- Fertigungszelle] --> CMC[CMC]
    H --> P[flexible Fertigungszelle] --> FMC[FMC]
    
    B --- |INFORMATION| 
    H --- |MATERIAL| 
    P --- |STRUKTUR|
```

*Bild 7-12: Struktur der rechnerintegrierten Fabrik [2]*

---

## Page 152

# Entwicklungstendenzen der CAD/CAM-Technologie

---

142

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 153

# 8 Schrifttum

1. Spur, G.; Krause, F.-L.: CAD-Technik (Lehr- und Arbeitsbuch für die Rechnerunterstützung in Konstruktion und Arbeitsplanung). Carl-Hanser-Verlag, München, Wien 1984.

2. Spur, G.: Produktionstechnik im Wandel. In: PTK ’83. Berlin 1983. Proc., Carl-Hanser-Verlag, München, Wien 1983.

3. Spur, G.; Krause, F.-L.: Aufbau und Einordnung von CAD-Systemen. In: Datenverarbeitung in der Konstruktion ’81. München 1981. Proc., VDI-Verlag, Düsseldorf, 1981 (VDI-Bericht 413), S.1-18.

4. Krause, F.-L.: Veränderungen der Konstruktionstätigkeit durch CAD-Systeme. In: PTK ’83. Berlin, 1983. Proc., Carl-Hanser-Verlag, München, Wien 1983.

5. Conrad, H.; Krause, F.-L.: Graphische Kommunikation in CAD-Systemen. In: SFB-57-Kolloquium 1980 (Produktionstechnik und Automatisierung). Carl-Hanser-Verlag, München 1980 (Sonderdruck aus ZwF).

6. Krause, F.-L.: Methoden zur Gestaltung von CAD-Systemen. Dr.-Ing.Diss. TU Berlin 1976.

7. Krause, F.-L.; Abramovici, M.: Aufbau und Leistungsstand von CAD-Arbeitsplätzen. In: Datenverarbeitung in der Konstruktion ’83. München 1983. Proc., VDI-Verlag, Düsseldorf, 1983 (VDI-Berichte 492), S.459-474.

8. Lewandowski, S.: Programmsysteme zur Automatisierung des technischen Zeichnens. Reihe Produktionstechnik, Bd. 1, Carl-Hanser-Verlag, München, Wien 1979.

9. Debler, H.: Beitrag zur rechnerunterstützten Verarbeitung von Werkstückinformationen in produktionsbezogenen Planungsprozessen. Dissertation, TU Berlin 1973.

10. Voelker, H.B.; Requicha, A.: Solid Modelling: A Historical Summary and Contemporary Assessment. IEEE Computer Graphics and Applications 2 (1982) 2, S. 9-26.

11. Spur, G.; Germer, H.-J.; Daßler, R.; Imam, M.: COMPAC-Aspects of Geometry Modelling. Proceedings of the MICAD 84, Feb. 1984, Paris.

---

## Page 154

# Schrifttum

12. Spur, G.; Schliep, W.: Integration of Mechanical Calculation Programs in CAD-Systems. Proceedings of the 5th International Conference and Exhibition on Computers in Design Engineering, Brighton Metropole Sussex UK, 30.3. - 1.4.1982.

13. APS: Short Term-Final Report 1981-84. KfK Karlsruhe, April 1985.

14. Pohlmann, G.: Rechnerinterne Objektdarstellung als Basis integrierter CAD-Systeme. Reihe Produktionstechnik, Bd. 27, Carl-Hanser-Verlag, München, Wien 1982.

15. Daßler, R.; Pistorius, E.: Vollständige Werkstückdarstellung mit COMPAC, HGF 80/45, Industrieanzeiger 102 (1982) 73, S. 62-63.

16. Gausemeier, J.: Eine Methode zur rechnerorientierten Darstellung technischer Objekte im Maschinenbau. Dissertation, TU Berlin 1977.

17. Hoffmann, H.; Imam, M.; Dokken, T.; Mellum, R.: Eine gemeinsame Datenbasis für Freiformflächen- und Volumenmodelle im APS-Geometriemodellierer. ZwF 80 (1985) 1 l, S. III-VIII.

18. Bornemann, G.: Die FORTRAN-Schnittstelle am Beispiel eines CAD-Systems. CAD/CAM Report 4 (1985) Nr. 4.

19. Spur, G.; Krause, F.-L.; Grottke, W.: Advanced Methods for generative Process Planning. 1st CIRP Working Seminar on Computer Aided Process Planning (CAPP), Paris, 22.-23. Jan. 1985.

20. Turowski, W.; Grottke, W.: Graphik in der automatisierten Arbeitsplanung. Proceedings CAMP '84, Berlin 1984.

21. AWF/REFA: Handbuch der Arbeitsvorbereitung, Teil I, Arbeitsplatz, Berlin, Köln, Frankfurt 1969.

22. Opitz, H.: Moderne Produktionstechnik. Stand und Tendenzen. Verlag W. Girardet, Essen 1970.

23. Pistorius, E.: Graphische Simulation von Drehprozessen. Dokumentation. CAMP '83, Berlin, VDE-Verlag 1983.

24. Turowski, W.: Schachtelplanerstellung und Planung von Brennschneidebearbeitungen mit CAPSY. HGF Kurzberichte, Industrieanzeiger, Nr. 86 vom 25.10.1985

---

## Page 155

## Schrifttum

25. Adamczyk, P.; Ernst, G.: Macro-Anwendung in EXAPT. Nutzung der Gruppentechnologie zur rationellen NC-Teileprogrammierung. tz für Metallbearbeitung 76 (1982) 8/12, S. 32-40.

26. Potthast, A.: Dynamische Simulationen des Bearbeitungsvorganges bei numerisch gesteuerten Drehmaschinen. Reihe Produktionstechnik, Bd. 46, Carl-Hanser-Verlag, München, Wien 1985.

27. Design Rules for the Integration of Industrial Robots into CIM-Systems. Operational Control for Robot System Integration into CIM, Systemplanning Implicit and Explicit Programming. 1st Report ESPRIT-Project No 623, EEC, Brüssel, July 85.

28. Imam, M.: Simulation von Fertigungsabläufen auf der Basis von 3D-Modellen. Vortrag im Rahmen eines HGF-Treffens am Institut für Steuerung von Werkzeugmaschinen. Universität Stuttgart, 20. Juni 1985.

29. Germer, H.-J.; Vosgerau, F.: Visualisierungsstrategien für dreidimensionale Geometrien im wirtschaftlichen Produktionsprozeß. Proceedings, CAMP ’85, Berlin 1985.

30. Spur, G.; Krause, F.-L.; Pistorius, E.: Integration von Konstruktions- und Arbeitsplanungsaufgaben mit CAD-Systemen. In: Datenverarbeitung in der Konstruktion ’83. München, 1983. Proc., VDI-Verlag, Düsseldorf 1983 (VDI-Bericht 492), S. 55-78.

31. VDI-Richtlinie 2213: Integrierte Herstellung von Konstruktions- und Fertigungsunterlagen. VDI-Verlag, Düsseldorf 1983.

32. Bienert, M.; Daßler, R.: Anwendung von IGES zum Austausch von 3D-Modellen am Beispiel des Systems COMPAC. Informatik Fachberichte 89, Fachgespräche auf der 14. GI-Jahrestagung, Braunschweig, Okt. 1984, Springer-Verlag.

33. Scheer, A.W.: Strategie zur Entwicklung eines CIM-Konzeptes. Informations-Management 1 (1986) 1, S. 50-56.

34. Krause, F.-L.; Abramovici, M.: Möglichkeiten zum verstärkten Einsatz von CAD in kleineren und mittleren Maschinenbaubetrieben. ZwF 77 (1982) 5, S. 201-206.

---

## Page 156

# Schrifttum

35. Spur, G.; Krause, F.-L.; Abramovici, M.: Eigenschaftskatalog zur technischen Analyse von CAD-Systemen. ZwF 78 (1983) 5, S. 221-230.

36. Abramovici, M.; Gross, G.: Schulungsmaßnahmen bei der Einführung von CAD. In: CAMP ’83. Berlin, 1983. Proc., VDE-Verlag GmbH, 1983, S. 926-940.

37. Spur, G.; Krause, F.-L.: Forschungsaufgaben für die Weiterentwicklung der CAD-Technik. Internationaler CAD-Kongreß Datenverarbeitung in der Konstruktion ’85, VDI, München, 30.-31. Okt. 1985.

38. Krause, F.-L.; Armbrust, P.; Bienert, M.: Methodbases and Product Models as a Basis for Integrated Design and Manufacturing. Proceedings of the II. International Conference of Manufacturing Science, Technology and Systems of the Future, Ljubljana, Yugoslavia, Sept. 1985.

39. Grabowski, H.; Köthe, M.; Krause, F.-L.; Hoffmann, H.; Nowacki, H.; Parlar, K.: Anforderungen an geometrisches Modellieren in Netzwerken. Darmstädter Kolloquium der graphischen Datenverarbeitung, 6.-10. Mai 1985.

40. Jansen, H.; Meyer, B.: CASUS – ein System zur Rekonstruktion von Volumenmodellen aus handskizzierten Ansichten. ZwF 79 (1984) 9, S. 426-434.

41. Spur, G.; Krause, F.-L.; Gross, G.: Veränderungen der Konstruktionsmethodik durch Anwendung von CAD-Systemen. International Conference on Engineering Design ICED 85, Hamburg, 26.-28. August 1985.

42. Ott, J.: CAD/CAM – immer noch ein Wagnis? Wt Zeitschrift für industrielle Fertigung 74 (1984) H. J., S. 387-389.

43. Pohlmann, G.: Einsatzmöglichkeiten eines volumenorientierten CAD/CAM-Systems. ZwF 79 (1984) H. 5, S. 215-218.

44. Krause, F.-L.: Leistungsvermögen von CAD-Systemen. ZwF 75 (1980) H. 2, S. 72-82.

45. Daßler, R.: Anwendungsorientierte Variation von Geometriemodellen für CAD-Systeme. Reihe Produktionstechnik-Berlin, Band 48, Carl-Hanser-Verlag München, Wien 1985.

---

## Page 157

# Schrifttum

46. EXAPT - Universelles NC-Programmiersystem. Firmenschrift EXAPT e.V., Peterstraße 1, Aachen 1982.

47. Segl, E.: MAP: Kommunikation ohne Grenzen? Design & Electronic, Okt. 1985, S. 135-143.

---

## Page 158

# Schrifttum

[The page contains no visible text or diagrams, only the heading "Schrifttum" and the page number "148".]

---

## Page 159

# Anhang: Norsk Data Dokumentation

## 9 Anhang: Norsk Data Dokumentation

Zu den in diesem Buch behandelten Themen ist die folgende Dokumentation aus dem Haus NORSK DATA erhältlich (Auswahl):

### ND-65.001 TECH2D 2D-Modul Benutzerhandbuch

Dieses Handbuch beschreibt die 2D-Funktionalität des Programmpakets TECHNOVISION.

### ND-65.002 TECHFTN 2D-FORTRAN-Schnittstelle Benutzerhandbuch

Eine ausführliche Beschreibung der FORTRAN-Schnittstelle des TECHNOVISIONS-Systems. Zusätzlich zur Dokumentation aller 2D-Unterprogrammnaufrufe werden auch die Prozeduren dargestellt, mit denen ein Anwender eigene Programme an die TECHNOVISION-Software anbinden kann.

### ND-65.003 TECHARC Archiv Benutzeranleitung

Dieses Handbuch behandelt die Organisation des TECHNOVISION-Archivs und die einzelnen Archivfunktionen.

### ND-65.004 TECHLIST Stücklistenmodul Benutzeranleitung

Die Basisfunktionen zur Erstellung und Verwaltung von Stücklisteninformationen im TECHNOVISION-Paket sind Inhalt dieser Dokumentation.

### ND-65.006 TECHVAR Variantenmodul Benutzerhandbuch

Dieses Handbuch beschreibt die Prinzipien und Funktionen der Variantenkonstruktion im CAD-System TECHNOVISION.

### ND-65.007 TECHAPT APT-NC-Schnittstelle Benutzeranleitung

Als eine Form der NC-Schnittstelle wird die Erstellung von APT-Dateien aus TECHNOVISION-Zeichnungen beschrieben.

### ND-65.009 TECH3D 3D-Modul Benutzerhandbuch

In diesem Handbuch sind die 3D-Funktionen von TECHNOVISION zur Generierung und Manipulation von Volumen erklärt.

---

## Page 160

# Anhang: Norsk Data Dokumentation

## ND-65.012 TECHNORM Normteile Benutzeranleitung

Diese Anleitung behandelt die Benutzung der Normteile-Bibliothek des TECHNOVISION-Systems.

## ND-65.014 TECHOFF Offline-Modul Benutzeranleitung

Das Offline-Modul dient zur Erstellung von Plots und IGES-Dateien. Das Handbuch gibt eine kurze Beschreibung, wie diese Funktionen auch im Batchbetrieb ausgeführt werden können.

## ND-65.016 TECHNOTIS NOTIS-WP-Schnittstelle Benutzeranleitung

TECHNOTIS ist der Kopplungsmodul zwischen dem CAD-System TECH-NOVISION und dem Büropaket NOTIS. Diese Anleitung erklärt, wie CAD-Zeichnungen in NOTIS-Texte übernommen werden können.

## ND-60.125 SINTRAN III Einführung

Eine Einführung in das NORSK DATA Betriebssystem SINTRAN III für Anwender ohne oder mit nur wenig Erfahrung im Umgang mit NORSK DATA Computern. Dieses Handbuch ist gedacht als Hilfe bei der täglichen Arbeit mit der Textverarbeitung und anderen Programmpaketen.

## ND-60.127 Das Datenbanksystem SIBAS-II Benutzerhandbuch

Dieses Handbuch behandelt alle Aspekte des Datenbanksystems SIBAS-II. Neben einer allgemeinen Einführung in Datenbankprinzipien werden sowohl Datenbankdefinitions- und Manipulationssprache als auch die notwendigen Serviceprogramme beschrieben.

## ND-60.128 SINTRAN III Referenzhandbuch

In alphabetischer Reihenfolge werden alle Kommandos und Monitoraufrufe des Betriebssystems beschrieben.

## ND-60.145 ND-FORTRAN Referenzhandbuch

Dieses Handbuch beschreibt die Implementation der Sprache FORTRAN für ND-Computer. Spracherweiterungen, die Benutzung des Compilers und die Mischung mit anderen Sprachen werden besonders behandelt.

---

## Page 161

# Anhang: Norsk Data Dokumentation

## ND-60.153 ACCESS Benutzerhandbuch

ACCESS ist die relationale Abfragesprache zur Datenbank SIBAS-II. In diesem Manual wird die Nutzung von ACCESS beschrieben, das heißt das Erstellen von Tabellen und das Formulieren von Abfragen über diese Tabellen.

## ND-60.163 COSMOS Benutzerhandbuch

Dies ist eine Anleitung für Anwender des ND-Kommunikationskonzepts COSMOS. Neben den Möglichkeiten, auf einem entfernten Rechner zu arbeiten, wird auch der Datenaustausch über das COSMOS-Netzwerk beschrieben.

## ND-60.179 USER ENVIRONMENT Referenzhandbuch

Dieses Handbuch beschreibt alle Funktionen der menügesteuerten Benutzerführung. In den ersten Kapiteln wird das System aus der Sicht des Anwenders beschrieben, in den weiteren Abschnitten werden die Funktionen aus der Sicht des Systembetreuers und des Anwendungsprogrammierers behandelt.

## ND-60.204 DIALOGUE Einführung

Die Produktfamilie ND-DIALOGUE umfaßt alle Werkzeuge rund um das Datenbanksystem SIBAS-II. Diese Dokumentation enthält einen Überblick über die Funktionen der einzelnen Werkzeuge.

## ND-63.001 Einführung in NOTIS-WP

NOTIS-WP ist der Editorteil des Büropakets NOTIS. Diese Einführung beinhaltet einen kompletten Trainingskurs.

## ND-63.002 NOTIS-WP Referenzhandbuch

Zusätzlich zum vorhergehenden Manual werden hier alle Funktionen von NOTIS-WP in Form eines Nachschlagewerks beschrieben.

## ND-63.013 NOTIS-RG Referenzhandbuch

Der Listengenerator NOTIS-RG dient dazu, Informationen aus der Datenbank in übersichtlicher Form auf Papier zu bringen. Das Handbuch enthält sowohl eine Benutzeranleitung zur Anwendung von NOTIS-RG als auch einen Referenzteil mit Erklärungen zu allen Kommandos und Funktionen.

---

## Page 162

# Anhang: Norsk Data Dokumentation

---

152

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 163

# Norsk Data – das Unternehmen

Norsk Data A.S entwickelt, produziert, verkauft und wartet eine kompatible Reihe von Computersystemen, deren Leistungsspektrum von der 16-Bit ND-100 SATELLITE Serie, der ND-100 COMPACT Serie und der ND-100/CX Serie bis zur Serie der 32-Bit ND-500/CX Superminicomputer reicht, die alle unter einem virtuellen Betriebssystem arbeiten. Norsk Data Computer (Zentraleinheit, Peripheriegeräte und System-Software) können als eigenständige Systeme und im Rechnerverbund eingesetzt werden. Norsk Data Computer werden vor allem 

1. für kommerzielle Datenverarbeitung, einschließlich Time-Sharing, Online-Transaktionsverarbeitung und Datenbank-Management,
2. für Büroautomation, Textverarbeitung und Wiedergewinnung abgespeicherter Informationen,
3. für wissenschaftliche und technische Anwendungen mit Anforderungen an hohe Verarbeitungsgeschwindigkeit, sowie
4. für Industrieautomation (CAD/CAM – Computer Aided Design/Computer Aided Manufacturing) genutzt.

Die Produkte der Gesellschaft werden in erster Linie an Endbenutzer verkauft, an Unternehmen aus Industrie, Handel, Banken, Versicherungen und andere Dienstleistungsbetriebe, an Behörden, Forschungsabteilungen, Hochschulen und Universitäten, Verteidigungsbehörden, Zeitungsverlage und Druckereien und in geringem Umfang an System-Häuser, die Norsk Data Computer auf OEM-Basis (Original Equipment Manufacturer/Wiederverkäufer) kaufen. Basiskonfigurationen von Norsk Data Computersystemen liegen zwischen nkr 135.000 und nkr 3,5 Mio.

Das Betriebssystem SINTRAN, das seit 1974 ständig weiterentwickelt und ergänzt wurde, ist ein interaktives, terminal-orientiertes Betriebssystem. Es ermöglicht den parallelen Ablauf mehrerer Programme in unterschiedlichen Programmiersprachen. Diese Fähigkeit ermöglicht die Anpassung von Norsk Data Systemen an viele Anwendungsbereiche, einschließlich Büroautomation, Industrieautomation (CAD/CAM), Datenbank-Management, Datenverarbeitung, Datenerfassung, Time-Sharing, Online-Transaktionsverarbeitung und technisch/wissenschaftliche Berechnungen.

Die Gesellschaft hat auch das COSMOS Netzwerk-System entwickelt. Es ermöglicht Kommunikation lokaler oder geographisch weit verteilter Norsk Data Systeme in einem Datenverarbeitungsnetzwerk untereinander sowie mit Rechnersystemen anderer Hersteller. Ebenso bietet Norsk Data Programmiersprachen und eine Reihe von Werkzeugen zur Programmentwicklung an, um die betriebsinterne Entwicklung von Anwendungssoftware des Kunden zu unterstützen. Norsk Data Hardware, System-Software und die Netzwerk-Systeme

Scanned by Jonny Oddene for Sintran Data © 2024

---

## Page 164

# Norsk Data – das Unternehmen

wurden gemäß dem Konzept der „System Architektur für Erweiterung“ („ND-SAFE“) entwickelt. Es enthält umfassende Ausbaumöglichkeiten jeder Konfiguration von Norsk Data Systemen. Alle Norsk Data 16-Bit und 32-Bit Computersysteme arbeiten mit demselben Betriebssystem und derselben Netzwerk-Software und können die gleichen Terminals und Peripheriegeräte benutzen. Zusätzlich erlaubt das Konzept des integrierten Informationssystems den Benutzern, vom gleichen Terminal aus die unterschiedlichen Anwendungen der Büroautomation, Online-Transaktionsverarbeitungen, kommerzielle Anwendungen und technisch/wissenschaftliche Berechnungen auszuführen.

Dadurch hat der Benutzer Zugriffsmöglichkeiten auf alle Informationen im Netzwerk, das auch Personal-Computer sowie gemeinsame lokale und zentrale Datenbanken enthalten kann. Die Gesellschaft ist davon überzeugt, daß die Integration ihrer Produkte durch ND-SAFE und das Konzept des integrierten Informationssystems wesentliche Grundlagen ihrer starken Position gegenüber dem Mitbewerb darstellen. Vertrieb und Kundendienst sind in 60 Büros in zehn Ländern organisiert. Außerhalb Norwegens ist Norsk Data in erster Linie durch firmeneigene Tochtergesellschaften in zehn Ländern vertreten, einschließlich England, Frankreich, den USA und der Bundesrepublik Deutschland (Norsk Data GmbH). Im Geschäftsjahr 1985 entfielen ca. 45 % des Gesamtumsatzes auf Länder außerhalb Norwegens.

Die Gesellschaft gründete 1973 ihre erste ausländische Niederlassung in Frankreich, in der Nähe der schweizerisch-französischen Grenze bei Genf. Seitdem hat Norsk Data Tochtergesellschaften in Schweden (1975), Dänemark (1976), der Bundesrepublik Deutschland, den USA (1978), England und der Schweiz (1980) gegründet. Seit 1975 hat sich die Gesellschaft zunehmend auf kommerzielle Anwendungen konzentriert, wie z.B. integrierte Text- und Datenverarbeitung, Datenbank-Management-Systeme, allgemeine Online-Transaktionsverarbeitung und CAD/CAM. Rund die Hälfte der Verkäufe wurden 1985 im Bereich der kommerziellen Anwendungen und der Büroautomation erzielt, ungefähr ein Drittel im Bereich der technischen Anwendung und der Rest im Bereich der wissenschaftlichen Forschung und Ausbildung an Hochschulen und Universitäten. Seit 1967 hat die Gesellschaft mehr als 4000 Computersysteme verkauft.

1977 gründete die Gesellschaft den Unternehmensbereich NORTEXT, um Zeitungsverlage und Druckereien mit integrierten Computersystemen zu beliefern. 1980 vergrößerte die Gesellschaft diesen Unternehmensbereich durch den Kauf von vier Unternehmen, die unter dem Namen Comtec in Norwegen, Schweden, Dänemark und in der Bundesrepublik Deutschland arbeiteten. Diese Unternehmen wurden 1981 mit dem Unternehmensbereich NORTEXT zur ND Comtec zusammengelegt. ND Comtec vertreibt integrierte Computersysteme für Zei-

---

## Page 165

# Norsk Data – das Unternehmen

tungsverlage und Druckereien, die für Textverarbeitung, graphische und kommerzielle Datenverarbeitung sowie zusätzliche Anwendungen konzipiert sind. 

Am 1. Juli 1983 erwarb Norsk Data 80 % der Dietz Computer Systeme GmbH, Bundesrepublik Deutschland, (einschließlich deren Tochtergesellschaft Dietz Technovision GmbH) für DM 5 Mio. und stockte diese Beteiligung 1984 auf 97 % auf, mit der Vereinbarung, die verbliebenen 3 % in den Jahren 1985/1986 erwerben zu können. Dietz Computer Systeme GmbH war ein Familienunternehmen der Minicomputerindustrie, mit einer installierten Basis von mehr als 3500 16-Bit-Minicomputersystemen und ca. 370 Angestellten. Norsk Data ist davon überzeugt, daß der Erwerb von Dietz dem Unternehmen durch die Erschließung einer großen Vertriebs- und Kundendienst-Organisation in der Bundesrepublik Deutschland sowie einer breiten Kundenbasis, eines Stammes von qualifizierten Mitarbeitern und der CAD/CAM-Produkte, die über das ND-Vertriebsnetz vermarktet werden können, Vorteile bietet. Die Integration von Norsk Data Dietz in die Norsk Data Gruppe ist 1985 abgeschlossen worden. Dies wurde durch die Umfirmierung in Norsk Data GmbH am 1. Oktober 1985 symbolisiert. Der Verkauf von Norsk Data Produkten stieg in der Bundesrepublik im Laufe des Jahres 1985 um 92 % auf nkr 101 Mio. Der Gesamtumsatz inklusive dem Kundendienst und dem Verkauf der letzten Dietz Computer stieg um 23 % auf nkr 172 Mio.

Die von der ehemaligen Dietz-Tochter Technovision entwickelten CAD/CAM Produkte wurden nach der Umstellung auf Norsk Data Computer vom Markt, insbesondere von der mechanischen Industrie, gut aufgenommen. Ein wesentlicher Teil der in der Bundesrepublik verkauften Produkte der Gesellschaft basiert auf diesen Systemen.

Ende Oktober 1984 wurde ein Vertrag zwischen MATRA in Frankreich und Norsk Data unterzeichnet, der die Zusammenarbeit beider Unternehmen auf dem schnell wachsenden Markt der Hochleistungs-Universalrechner zum Inhalt hat. Norsk Data beliefert MATRA mit Hard- und Software, die von MATRA zu Konfiguration integriert und für technisch/wissenschaftliche Anwendungen (z.B. für die Raumfahrt) angeboten werden. Eine weitere internationale Kooperation wurde 1985 mit der Electronics Corporation of India Limited (ECIL) über Produktion und Vertrieb von Norsk Data Produkten in Indien vereinbart.

```
[Photo: Scanned by Jonny Oddene for Sintran Data © 2024]
```

---

## Page 166

I'm sorry, but the image appears to be blank. Could you provide another image or scan of the page you need converted to Markdown?

---


%------------------------------------------------------------------------------

% EM USO NORMAL, ESTE ARQUIVO NÃO DEVE SER MODIFICADO!

% Esta classe define o padrão para dissertações, teses e documentos
% correlatos produzidos no Programa de Pós-Graduação em Informática
% da Universidade Federal do Paraná, em Curitiba PR.
%
% Versão distribuída com o pacote ufprdown, ajustada ao Manual de
% Normalização de Documentos Científicos da UFPR (SiBi, 2. ed., 2024);
% as seções do manual são citadas nos comentários como "Man.".
%
% Esta classe segue o modelo da classe "book" e aceita todas as suas opções.
% Ela também define as seguintes opções específicas:
%
%    defesa: versão prévia (sem capa, ficha, aprovação, dedicatória e
%            agradecimentos)
%    final:  versão final (com todas as páginas iniciais)
%
% Nas duas versões o texto usa espaçamento 1,5 (Man. 3.2).

% Os seguintes ambientes e comandos também são definidos:
%
% \descr{...}		: descrição do documento na folha de rosto
% \instit{short}{long}	: instituição (abreviado e por extenso)
% \advisor{Nome}	: define o orientador
% \coadvisor{Nome}	: define o coorientador, se houver
% \advisorlabel{Rótulo}	: rótulo do orientador (Orientador/Orientadora)
% \coadvisorlabel{Rótulo}: rótulo do coorientador
% \titleen{Título}	: título em inglês, impresso na página do abstract
% \datadoi{DOI}		: DOI dos dados de pesquisa, impresso após as palavras-chave
% \field{Área}		: define a área de concentração da pesquisa
% \local{Cidade}	: define o local da defesa
% \keywords{}{}...	: define três palavras-chave e três keywords
% \coverimage{}		: define a imagem de fundo da capa
% \begin{resumo}	: define a página de resumo
% \begin{abstract}	: define a página de abstract
% \begin{agradece}	: define a página de agradecimentos
% \begin{dedica}	: define a página de dedicatória
% \begin{ficha}		: define a ficha catalográfica
% \begin{aprovacao}	: define a folha de aprovação
%
% Software fornecido sob a licença GNU GPL. Pode ser usada e modificada
% livremente, desde que mantidas as informações deste cabeçalho.
%
% Autoria: prof. Carlos A. Maziero, DInf/UFPR (maziero@inf.ufpr.br)

%------------------------------------------------------------------------------

% definição da classe e versão
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{ppginf}[2026/11/29 Manuscript LaTeX class for PPGInf/UFPR (ufprdown, UFPR manual 2024)]

%------------------------------------------------------------------------------

% OPÇÕES DESTA CLASSE

% flags de controle
\newif\iffinalmode	% versão final do documento? default false
\finalmodefalse
\newif\ifmetadata	% incluir metadados no PDF? default false
\metadatafalse

% defesa: menos páginas iniciais
\DeclareOption{defesa}{\finalmodefalse}

% final: todas as páginas iniciais
\DeclareOption{final}{\finalmodetrue}

% metadados: inclui metadados no PDF
\DeclareOption{metadados}{\metadatatrue}

% demais opções devem ser encaminhadas à classe de base (book)
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{book}}

% processa as opcoes definidas acima
\ProcessOptions

%------------------------------------------------------------------------------

%% Carregar a classe de base
\iffinalmode
  \if@twoside
    \LoadClass[12pt,a4paper,twoside]{book}	% twoside na final
  \else%
    \LoadClass[12pt,a4paper,oneside]{book}	% oneside na final
  \fi
\else
  \if@twoside
    \LoadClass[12pt,a4paper,twoside]{book}	% twoside na defesa
  \else%
    \LoadClass[12pt,a4paper,oneside]{book}	% oneside na defesa
  \fi
\fi

% ------------------------------------------------------------------------------

% suporte a texto com múltiplas linguas
\usepackage{babel}
\usepackage{iflang}

% caixa alta que preserva matemática, \ref, \label e \cite em títulos
\RequirePackage{textcase}
\RequirePackage{etoolbox}
% preserva também o primeiro argumento de citações e links do pandoc
\ifdefined\AddToNoCaseChangeList
  \AddToNoCaseChangeList{\eqref}
  \AddToNoCaseChangeList{\pageref}
  \AddToNoCaseChangeList{\autoref}
  \AddToNoCaseChangeList{\citeproc}
  \AddToNoCaseChangeList{\hyperlink}
  \AddToNoCaseChangeList{\hypertarget}
  \AddToNoCaseChangeList{\href}
  \AddToNoCaseChangeList{\url}
  \AddToNoCaseChangeList{\includegraphics}
\fi

% nomes dos capítulos/seções/campos/etc em português e inglês
\IfLanguageName{brazilian}
{
  \def\@listacronyms{LISTA DE ACR\^ONIMOS}
  \def\@listsymbols{LISTA DE S\'IMBOLOS}
  \def\@chapthanks{AGRADECIMENTOS}
  \def\@tagappendix{AP\^ENDICE}
  \def\@tagfield{\'Area de concentra\c{c}\~ao}
  \def\@tagadvisor{Orientador}
  \def\@tagcoadvisor{Coorientador}
}
{
  \def\@listacronyms{LIST OF ACRONYMS}
  \def\@listsymbols{LIST OF SYMBOLS}
  \def\@chapthanks{ACKNOWLEDGEMENTS}
  \def\@tagappendix{APPENDIX}
% a Bib/UFPR exige que a folha de rosto seja em português, exceto o título :-(
%  \def\@tagfield{Field}
%  \def\@tagadvisor{Advisor}
%  \def\@tagcoadvisor{Co-advisor}
  \def\@tagfield{\'Area de concentra\c{c}\~ao}
  \def\@tagadvisor{Orientador}
  \def\@tagcoadvisor{Coorientador}
}

%------------------------------------------------------------------------------

% ajustar dimensões da página e margens

\RequirePackage{geometry}
\geometry{a4paper}
\geometry{right=2cm,left=2cm,top=3cm,bottom=2cm}
% cabeçalho informado ao geometry para que as margens superior e inferior
% meçam 3 cm e 2 cm; número da página a 2 cm da borda superior
\geometry{headheight=15pt,headsep=16.87pt}
\geometry{bindingoffset=1cm}

%------------------------------------------------------------------------------

% ajustar formato dos títulos nas seções

\RequirePackage[explicit]{titlesec}

% espaço de um caractere entre o indicativo e o título (Man. 3.4.2 b)
\newcommand{\numberspacing}{\fontdimen2\font}

% títulos sem divisão silábica; linhas seguintes sob a primeira letra do
% título (Man. 3.4.1 h), garantido pelo formato "hang"
\newcommand{\ufpr@titlepar}{\raggedright\hyphenpenalty=10000 \exhyphenpenalty=10000 }

% seção primária: maiúsculas em negrito (Man. 3.4.1 e)
\titleformat{\chapter}[hang]
  {\normalfont\normalsize\bfseries\ufpr@titlepar}
  {\thechapter}
  {\numberspacing}
  {\MakeTextUppercase{#1}}

% seção secundária: maiúsculas sem negrito (Man. 3.4.1 f)
\titleformat{name=\section}[hang]
  {\normalfont\normalsize\ufpr@titlepar}
  {\thesection}
  {\numberspacing}
  {\MakeTextUppercase{#1}}

% seções terciária, quaternária e quinária: só a inicial maiúscula, sem
% destaque (Man. 3.4.1 g; Figura 4)
\titleformat{name=\subsection}[hang]
  {\normalfont\normalsize\ufpr@titlepar}
  {\thesubsection}
  {\numberspacing}
  {#1}

\titleformat{name=\subsubsection}[hang]
  {\normalfont\normalsize\ufpr@titlepar}
  {\thesubsubsection}
  {\numberspacing}
  {#1}

\titleformat{name=\paragraph}[hang]
  {\normalfont\normalsize\ufpr@titlepar}
  {\theparagraph}
  {\numberspacing}
  {#1}

% título sem indicativo numérico: centralizado, maiúsculas em negrito
% (Man. 3.4.5)
\titleformat{name=\chapter,numberless}[block]
  {\normalfont\normalsize\bfseries\centering\hyphenpenalty=10000 \exhyphenpenalty=10000 }
  {}
  {0pt}
  {\MakeTextUppercase{#1}}

% seções não numeradas dentro dos capítulos
\titleformat{name=\section,numberless}[hang]
  {\normalfont\normalsize\ufpr@titlepar}
  {}
  {0pt}
  {\MakeTextUppercase{#1}}

\titleformat{name=\subsection,numberless}[hang]
  {\normalfont\normalsize\ufpr@titlepar}
  {}
  {0pt}
  {#1}

\titleformat{name=\subsubsection,numberless}[hang]
  {\normalfont\normalsize\ufpr@titlepar}
  {}
  {0pt}
  {#1}

\titleformat{name=\paragraph,numberless}[hang]
  {\normalfont\normalsize\ufpr@titlepar}
  {}
  {0pt}
  {#1}

% uma linha em branco (espaço 1,5) antes e depois dos títulos
% (Man. 3.2 e; 3.4.2 f)
\titlespacing*{name=\chapter}			{0pt}{0pt}{\baselineskip}
\titlespacing*{name=\chapter,numberless}	{0pt}{0pt}{\baselineskip}
\titlespacing*{\section}			{0pt}{\baselineskip}{\baselineskip}
\titlespacing*{\subsection}			{0pt}{\baselineskip}{\baselineskip}
\titlespacing*{\subsubsection}			{0pt}{\baselineskip}{\baselineskip}
\titlespacing*{\paragraph}			{0pt}{\baselineskip}{\baselineskip}

% numera até a seção quinária (Man. 3.4.2 e) e lista todas no sumário
\setcounter{secnumdepth}{4}
\setcounter{tocdepth}{4}

%------------------------------------------------------------------------------

% ajustar formato das entradas no sumário

\RequirePackage{titletoc}

% coluna dos indicativos; os títulos alinham-se pela margem do
% indicativo mais extenso (Man. 4.17 h, i)
\newcommand{\leftindent}{18mm}
\newcommand{\dotspacing}{0.75pc}	% espaçamento dos pontinhos

% espaço vertical extra entre entradas (zero: espaçamento 1,5 do texto,
% Man. 4.17 g)
\newcommand{\linespacing}{0.0ex}

% entradas sem divisão silábica
\newcommand{\ufpr@tocpar}{\hyphenpenalty=10000 \exhyphenpenalty=10000 \emergencystretch=3em }

% capítulo; títulos sem indicativo numérico também em maiúsculas, como
% no texto (Man. 4.17 g)
\titlecontents{chapter}
  [\leftindent]
  {\normalfont\normalsize\bfseries\ufpr@tocpar}
  {\contentslabel{\leftindent}\MakeTextUppercase}
  {\MakeTextUppercase}
  {\titlerule*[\dotspacing]{.}\contentspage}
  [\vspace{\linespacing}]

% seção
\titlecontents{section}
  [\leftindent]
  {\normalfont\normalsize\ufpr@tocpar}
  {\contentslabel{\leftindent}\MakeTextUppercase}
  {\MakeTextUppercase}
  {\titlerule*[\dotspacing]{.}\contentspage}
  [\vspace{\linespacing}]

% subseção
\titlecontents{subsection}
  [\leftindent]
  {\normalfont\normalsize\ufpr@tocpar}
  {\contentslabel{\leftindent}}
  {}
  {\titlerule*[\dotspacing]{.}\contentspage}
  [\vspace{\linespacing}]

% subsubseção
\titlecontents{subsubsection}
  [\leftindent]
  {\normalfont\normalsize\ufpr@tocpar}
  {\contentslabel{\leftindent}}
  {}
  {\titlerule*[\dotspacing]{.}\contentspage}
  [\vspace{\linespacing}]

% seção quinária
\titlecontents{paragraph}
  [\leftindent]
  {\normalfont\normalsize\ufpr@tocpar}
  {\contentslabel{\leftindent}}
  {}
  {\titlerule*[\dotspacing]{.}\contentspage}
  [\vspace{\linespacing}]

% incluir versões unnumbered?

% EXIGÊNCIA DA BIB@UFPR
% sumário: adiciona entrada para bibliografia e remove entradas
% de sumário, lista de figuras e lista de tabelas.
\RequirePackage[nottoc,notlot,notlof]{tocbibind}

%------------------------------------------------------------------------------

% entradas das listas de ilustrações e de tabelas: tipo, número, traço,
% título em maiúsculas, pontilhado e página (Man. 4.13 e; 4.14); as linhas
% seguintes alinham-se sob o início do título
\newcommand{\ufprlistentry}[2]{% #1: tipo de entrada; #2: nome impresso
  \titlecontents{#1}
    [0pt]
    {\normalfont\normalsize\ufpr@tocpar}
    {\contentspush{#2\ \thecontentslabel\ --\ }\MakeTextUppercase}
    {\contentspush{#2\ --\ }\MakeTextUppercase}
    {\titlerule*[\dotspacing]{.}\contentspage}
    [\vspace{\linespacing}]}
\ufprlistentry{figure}{\figurename}
\ufprlistentry{table}{\tablename}

% sem o espaço que a classe book insere entre capítulos nas listas
\patchcmd{\@chapter}{\addtocontents{lof}{\protect\addvspace{10\p@}}}{}{}{}
\patchcmd{\@chapter}{\addtocontents{lot}{\protect\addvspace{10\p@}}}{}{}{}

%------------------------------------------------------------------------------

% ajustes dos apêndices (título e sumário)

% maiúsculas na entrada do sumário; no marcador do PDF, que não aceita o
% comando, o título fica como foi escrito
\newcommand{\ufpr@tocupper}[1]{\texorpdfstring{\MakeTextUppercase{#1}}{#1}}

% https://stackoverflow.com/questions/717316/how-to-make-appendix-appear-in-toc-in-latex, adaptado

\newcommand\appendix@chapter[1]{%
  \refstepcounter{chapter}%
  \orig@chapter*{\@tagappendix\ \@Alph\c@chapter\ --\ #1}%
  \addcontentsline{toc}{chapter}{\@tagappendix\ \@Alph\c@chapter\ --\ \ufpr@tocupper{#1}}}%
\let\orig@chapter\chapter
\g@addto@macro\appendix{\let\chapter\appendix@chapter}

%------------------------------------------------------------------------------

% indentar o primeiro parágrafo (português) em 15mm
\setlength{\parindent}{15mm}
\IfLanguageName{brazilian}
{
  \RequirePackage{indentfirst}
}
{
  % em inglês, espaço entre parágrafos deve aumentar um pouco
}

% espaçamento entre linhas: 1,5 nas duas versões (Man. 3.2 b); com o
% setspace a distância entre linhas de base é 1,5 x 12 pt = 18 pt
\RequirePackage{setspace}
\onehalfspacing

% alíneas (Man. 3.4.3): rótulo a), b) no recuo de parágrafo, linhas
% seguintes sob a primeira letra do texto, entrelinhamento normal
\RequirePackage{enumitem}
\setlist{topsep=0pt,partopsep=0pt,itemsep=0pt,parsep=0pt,
         labelsep=0.5em,leftmargin=*,align=left}
\setlist[1]{labelindent=\parindent}
\setlist[2]{labelindent=0pt}
\setlist[3]{labelindent=0pt}
\setlist[enumerate]{label=\alph*)}
% subalíneas (Man. 3.4.4): traço, sob a primeira letra do texto da alínea
\setlist[itemize]{label=--}

% citação direta longa: recuo de 4 cm, tamanho 10, espaço simples
% (Man. 3.1 d; 3.2 c, i)
\renewenvironment{quote}{%
  \list{}{%
    \leftmargin=40mm%
    \rightmargin=0mm%
    \topsep=\baselineskip%
    \parsep=0pt%
  }%
  \footnotesize\setstretch{1}%
  \item\relax}%
{\endlist}

% idem, ambiente quotation
\renewenvironment{quotation}{%
  \list{}{%
    \leftmargin=40mm%
    \rightmargin=0mm%
    \topsep=\baselineskip%
    \listparindent 0.5\parindent%
    \itemindent    \listparindent
    \parsep        \z@ \@plus\p@}%
  \footnotesize\setstretch{1}%
  \item\relax}
{\endlist}

% legendas: tamanho 10, espaço simples (Man. 3.1 d; 3.2 c); o formato
% completo é definido em setup/abnt-ufpr.tex
\RequirePackage{caption}
\captionsetup{skip=6pt}
\captionsetup{font={footnotesize,singlespacing}}

% nota de rodapé: tamanho 10, espaço simples, linhas seguintes sob a
% primeira letra do texto (Man. 8.8)
\renewcommand{\@makefntext}[1]{%
  \setbox\@tempboxa\hbox{\@makefnmark\,}%
  \parindent\z@
  \leftskip\wd\@tempboxa
  \noindent\llap{\box\@tempboxa}#1}
% numeração única e consecutiva em todo o trabalho (Man. 8.8)
\counterwithout{footnote}{chapter}

% relaxar o espaçamento entre caracteres; segundo o manual
% http://texdoc.net/texmf-dist/doc/latex/l2tabu-english/l2tabuen.pdf,
% \sloppy não deve ser usado, ao invés disso usar estes parâmetros:
\tolerance 1414
\hbadness 1414
\emergencystretch 1.5em
\hfuzz 0.3pt
\widowpenalty=10000
\vfuzz \hfuzz
\raggedbottom

% impedir linhas órfãs/viúvas (linhas isoladas no início/fim de uma página)
\clubpenalty=10000
\widowpenalty=10000
\displaywidowpenalty 10000
\raggedbottom

% evitar quebra de footnotes em mais de uma página
\interfootnotelinepenalty=1000

% usar URLs na bibliografia (precisa ficar aqui pois conflita com outros pacotes)
\usepackage[obeyspaces,hyphens]{url}

% para adicionar imagem de fundo à capa
\RequirePackage{wallpaper}

%------------------------------------------------------------------------------

% CONTROLE DE NUMERAÇÃO DE PÁGINAS

% formatação de cabeçalho e rodapé
\RequirePackage{fancyhdr}

% sem linhas separadoras para cabeçalho e rodapé
\renewcommand{\headrulewidth}{0pt}
\renewcommand{\footrulewidth}{0pt}

% EXIGÊNCIA DA BIB@UFPR
% a numeração da introdução deve considerar as páginas preliminares, 
% i.e. não começa em 1). Caso as regras de sua universidade sejam "normais",
% comente as linhas abaixo.
\renewcommand\pagenumbering[1]{%
  %\global\c@page\@ne % this resets the counter
  \gdef\thepage{\csname @#1\endcsname\c@page}%
}

% define o estilo de página do preâmbulo (páginas iniciais) do documento
\fancypagestyle{frontmatter}{
  \fancyhf{}
}

% define o estilo de página do corpo do documento (capítulos)
\fancypagestyle{mainmatter}{
  \fancyhf{}
  \if@twoside
    \fancyhead[LE,RO]{\footnotesize\thepage}
  \else
    \fancyhead[R]{\footnotesize\thepage}
  \fi
}

% define o estilo default "plain" como nulo nas páginas iniciais (frontmatter)
% e igual a mainmatter no corpo do documento (para por números de página na
% primeira página de cada capítulo).
\fancypagestyle{plain}{
  \fancyhf{}
  \if@mainmatter
    \if@twoside
      \fancyhead[LE,RO]{\footnotesize\thepage}
    \else
      \fancyhead[R]{\footnotesize\thepage}
    \fi
  \fi
}

%------------------------------------------------------------------------------

% CONTROLE DO PDF GERADO

% pacotes para gerar um arquivo PDF "rico" (bookmarks, links, metadados)
\RequirePackage[plainpages,pdfpagelabels]{hyperref}	% PDF com links, metadados
\RequirePackage{bookmark}				% cria um índice no PDF

% ajustar metadados e propriedades do PDF gerado
\hypersetup{
  % pdftitle, author, etc definidos mais abaixo
%  bookmarks   = true,
%  pageanchor  = false,
  hypertexnames = false,
%  bookmarkstype = page,
  pdfview     = Fit,
  pdfborder   = {0 0 0},
  colorlinks  = false,
  linkcolor   = blue,
  anchorcolor = blue,
  citecolor   = blue,
  filecolor   = blue,
%  pagecolor   = blue,
  urlcolor    = blue
}

\RequirePackage{microtype}	% melhorar a qualidade da tipografia no PDF

%------------------------------------------------------------------------------

% COMANDOS PARA DEFINIÇÕES FEITAS NO MAIN.TEX

% definição de autor, orientador, local, área, palavras-chave, etc
% valores default (não mudá-los, pois poderão ser testados em macros)
\def\@advisor{}			% orientador
\def\@coadvisor{}		% coorientador
\def\@field{}			% área de concentração
\def\@local{}			% local
\def\@descr{}			% descrição do documento
\def\@instshort{undef}		% instituição (abreviação)
\def\@instlong{undef}		% instituição (por extenso)
\def\@pcs{}			% palavras-chave
\def\@kws{}			% keywords
\def\@coverimg{}		% imagem de fundo da capa
\def\@titleen{}			% título em inglês
\def\@datadoi{}			% DOI dos dados de pesquisa

% instituição
\newcommand{\instit}[2]{
  \def\@instshort{#1}
  \def\@instlong{#2}
}

% descrição do documento na folha de rosto
\newcommand{\descr}[1]{\def\@descr{#1}}

% orientadores
\newcommand{\advisor}[1]{\def\@advisor{#1}}
\newcommand{\coadvisor}[1]{\def\@coadvisor{#1}}

% rótulos do orientador e do coorientador (Orientador/Orientadora)
\newcommand{\advisorlabel}[1]{\def\@tagadvisor{#1}}
\newcommand{\coadvisorlabel}[1]{\def\@tagcoadvisor{#1}}

% título em inglês, impresso na página do abstract (Res. 05/26-CEPE, art. 39)
\newcommand{\titleen}[1]{\def\@titleen{#1}}

% DOI dos dados depositados na Base de Dados Científicos da UFPR
% (Res. 05/26-CEPE, art. 46); impresso após as palavras-chave e as keywords
\newcommand{\datadoi}[1]{\def\@datadoi{#1}}
\newcommand{\printdatadoi}{\url{https://doi.org/\@datadoi}}

% área/tema do texto
\newcommand{\field}[1]{\def\@field{#1}}

% local (cidade)
\newcommand{\local}[1]{\def\@local{#1}}

% palavras-chave em português e inglês
\newcommand{\pchave}[1]{\def\@pcs{#1}}
\newcommand{\keyword}[1]{\def\@kws{#1}}

% imagem de fundo da capa
\newcommand{\coverimage}[1]{\def\@coverimg{#1}}

%------------------------------------------------------------------------------

% AMBIENTES DA PARTE INICIAL DO DOCUMENTO

% ficha catalográfica: fica no verso da folha de rosto e não entra na
% contagem de páginas (Man. 3.3 c; 4.5.2)
\newenvironment{ficha}
{
  \if@twoside
    % nada
  \else
    \addtocounter{page}{-1}
  \fi
}
{\clearpage}

% folha de aprovação
\newenvironment{aprovacao}
{}
{\cleardoublepage}

% agradecimentos: texto em espaço 1,5 com recuo de parágrafo (Man. 4.9)
\newenvironment{agradece}
{
  \chapter*{\@chapthanks}
}{
  \vfill
  \cleardoublepage
}

% dedicatória: sem título, tamanho 12, espaço 1,5 (Man. 3.4.6; 4.8)
\newenvironment{dedica}
{
  \vspace*{\fill}
  \hfill
  \begin{minipage}[b]{6cm}
  \raggedright\hyphenpenalty=10000 \exhyphenpenalty=10000
  \em
}{
  \end{minipage}
  \cleardoublepage
}

% resumo: parágrafo único em espaço simples; palavras-chave logo abaixo
% (Man. 3.2 c; 4.11)
\newenvironment{resumo}
{
  \chapter*{RESUMO}
  % texto deve ser formatado em português
  \begin{otherlanguage}{brazilian}
  \setstretch{1}\noindent\ignorespaces
}{
  % somente mostrar palavras-chave se estiverem definidas
  \ifx\@pcs\@empty
  \else
    \par\vspace{\baselineskip}
    \noindent{Palavras-chave:} {\@pcs}
  \fi
  \ifx\@datadoi\@empty
  \else
    \par\vspace{\baselineskip}
    \noindent{Dados de pesquisa:} \printdatadoi.
  \fi
  \par
  \end{otherlanguage}
  \vfill
  \cleardoublepage
}

% abstract: mesmos critérios do resumo (Man. 4.12); o título em inglês,
% quando definido, vem logo após o título da seção
\newenvironment{abstract}
{
  \chapter*{ABSTRACT}
  % texto deve ser formatado em inglês
  \begin{otherlanguage}{english}
  \setstretch{1}
  \ifx\@titleen\@empty
  \else
    {\centering\hyphenpenalty=10000 \exhyphenpenalty=10000
     \MakeTextUppercase{\@titleen}\par}
    \vspace{\baselineskip}
  \fi
  \noindent\ignorespaces
}{
  % somente mostrar keywords se estiverem definidas
  \ifx\@kws\@empty
  \else
    \par\vspace{\baselineskip}
    \noindent{Keywords:} {\@kws}
  \fi
  \ifx\@datadoi\@empty
  \else
    \par\vspace{\baselineskip}
    \noindent{Research data:} \printdatadoi.
  \fi
  \par
  \end{otherlanguage}
  \vfill
  \cleardoublepage
}

% alguns ambientes só aparecem na versão final
\iffinalmode
  % nada
\else
  % na versão de defesa, esses ambientes não geram nada
  \renewenvironment{ficha}     {\comment} {\endcomment}
  \renewenvironment{aprovacao} {\comment} {\endcomment}
  \renewenvironment{agradece}  {\comment} {\endcomment}
  \renewenvironment{dedica}    {\comment} {\endcomment}
\fi

%------------------------------------------------------------------------------

% listas de figuras e tabelas, sumário, referências
% ajustes feitos usando comandos do pacote Babel
\IfLanguageName{brazilian}
{
  \addto{\captionsbrazilian}
  {
    \renewcommand{\listfigurename}{LISTA DE FIGURAS}
    \renewcommand{\listtablename}{LISTA DE TABELAS}
    \renewcommand{\contentsname}{SUM\'ARIO}
    \renewcommand{\bibname}{REFER\^ENCIAS}
    % outros campos em .../babel-portuges/portuges.ldf
  }
}
{
  \addto{\captionsenglish}
  {
    \renewcommand{\listfigurename}{LIST OF FIGURES}
    \renewcommand{\listtablename}{LIST OF TABLES}
    \renewcommand{\contentsname}{CONTENTS}
    \renewcommand{\bibname}{REFERENCES}
  }
}

% listas de siglas e de símbolos: tamanho 12, espaço 1,5, alinhadas à
% margem esquerda (Man. 4.15 e; 4.16 d)
\newif\ifufpr@inlist	% dentro delas as tabelas mantêm o tamanho 12
\ufpr@inlistfalse
\newenvironment{listaacron}
{
  \chapter*{\@listacronyms}
  \ufpr@inlisttrue
  \setlength{\LTpre}{0pt}% mesma distância do título que nas demais listas
  \edef\ufpr@savedtable{\the\c@table}% a lista não consome número de tabela
}{
  \setcounter{table}{\ufpr@savedtable}
  \vfill
  \cleardoublepage
}

\newenvironment{listasimb}
{
  \chapter*{\@listsymbols}
  \ufpr@inlisttrue
  \setlength{\LTpre}{0pt}%
  \edef\ufpr@savedtable{\the\c@table}%
}{
  \setcounter{table}{\ufpr@savedtable}
  \vfill
  \cleardoublepage
}

%------------------------------------------------------------------------------

% CONSTRUÇÃO DAS PÁGINAS INICIAIS

\renewcommand{\titlepage}
{
  % ajustar tags do PDF final (só funciona bem se estiver aqui)
  \ifmetadata
    \hypersetup{
      pdftitle    = {\@title},
      pdfauthor   = {\@author},
      pdfsubject  = {\@field},
      pdfproducer = {\@instshort\ - \@instlong},
      pdfcreator  = {LaTeX, using PPGInf/UFPR class},
      pdfkeywords = {\@pcs, \@kws}
    }
  \else
    \hypersetup{
      pdftitle    = {},
      pdfauthor   = {},
      pdfsubject  = {},
      pdfproducer = {},
      pdfcreator  = {},
      pdfkeywords = {}
    }
    \pdfinfoomitdate 1
  \fi

  % PRIMEIRA CAPA (SÓ NA VERSÃO APROVADA)

  \iffinalmode

    % imagem de fundo da capa, se estiver definida em main.tex
    \ifx\@coverimg\@empty
    \else
      \ThisCenterWallPaper{1.0}{\@coverimg}
    \fi

    % conteúdo da capa
    % tamanho 12, maiúsculas, centralizado, espaço 1,5 (Man. 4.3)
    {\centering\hyphenpenalty=10000 \exhyphenpenalty=10000
      \MakeTextUppercase{\@instlong}\par
      \vspace{2cm}
      \MakeTextUppercase{\@author}\par
      \vfill
      \vspace{-1cm}
      {\DeclareRobustCommand\\{\linebreak}%
       \MakeTextUppercase{\@title}\par}
      \vfill
      \MakeTextUppercase{\@local} \\
      \MakeTextUppercase{\@date}\par}
    \cleardoublepage

    % EXIGÊNCIA DA BIB@UFPR
    % reiniciar numeração de páginas, para não contar a capa;
    % segundo a bib@UFPR a capa não deve contar como página
    \setcounter{page}{1}
  \fi

%  \clearpage

  % FOLHA DE ROSTO (Man. 4.5.1)

  % autor na primeira linha
  {\centering\MakeTextUppercase{\@author}\par}

  % título a partir da 13ª linha, espaço 1,5, sem divisão silábica
  \vspace*{11\baselineskip}
  {\centering\hyphenpenalty=10000 \exhyphenpenalty=10000
   \DeclareRobustCommand\\{\linebreak}%
   \MakeTextUppercase{\@title}\par}

  % na versão de defesa, indicar data de compilação do documento
  \iffinalmode
    % do nothing
  \else
    {\centering\footnotesize
      \IfLanguageName{brazilian}
      {
        (\emph{vers\~ao pr\'e-defesa, compilada em \today})
      }{
        (\emph{pre-defense version, compiled at \today})
      }
    \par}
  \fi

  % duas linhas em branco após o título
  \vspace{2\baselineskip}

  % nota sobre a natureza do trabalho: a partir da metade da folha,
  % tamanho 10, espaço simples
  \hfill
  \begin{minipage}{8cm}
  \footnotesize\setstretch{1}
  \hyphenpenalty=10000 \exhyphenpenalty=10000 \emergencystretch=3em

    % descrição do documento, se estiver definida em main.tex
    \ifx\@descr\@empty
    \else
      \@descr.
    \fi

    % área de concentração, se estiver definida em main.tex
    \ifx\@field\@empty
    \else
      \par\vspace{\baselineskip}
      \@tagfield: \@field.
    \fi

    % orientador, separado da nota por uma linha em branco
    \ifx\@advisor\@empty
    \else
      \par\vspace{\baselineskip}
      \@tagadvisor: \@advisor
    \fi

    % coorientador, se estiver definido em main.tex
    \ifx\@coadvisor\@empty
    \else
      \par\vspace{\baselineskip}
      \@tagcoadvisor: \@coadvisor
    \fi

  \end{minipage}

  \vfill

  % local na penúltima linha e ano na última
  {\centering
    \MakeTextUppercase{\@local} \\
    \MakeTextUppercase{\@date}\par}

  % encerra esta página; a ficha catalográfica vem a seguir, no verso
  \clearpage

  % that's all, folks!
}

%------------------------------------------------------------------------------

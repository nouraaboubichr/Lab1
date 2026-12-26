#!/usr/bin/env bash
# Usage : bash lab.sh "Nom Prenom" "email@example.com" [identifiant_github]
# Créez d'abord sur GitHub un dépôt VIDE nommé TP_GiT.
set -e
NOM="${1:?donnez votre nom}"; EMAIL="${2:?donnez votre email}"; GH="$3"
BASE="$PWD/tp_git_travail"
[ -e "$BASE" ] && { echo "$BASE existe deja : supprimez-le ou renommez-le"; exit 1; }
mkdir -p "$BASE"; cd "$BASE"
etape(){ printf '\n===== %s =====\n' "$1"; }
ident(){ git config user.name "$NOM"; git config user.email "$EMAIL"; }
save(){ git add "$1"; git commit -m "$2"; }

etape "1 : version et configuration"
git --version
git config --global user.name "$NOM"
git config --global user.email "$EMAIL"
git config --global --list

etape "2-4 : depot sandwich + burger.txt"
mkdir sandwich; cd sandwich; git init; git symbolic-ref HEAD refs/heads/master; ident
printf 'steak\nsalade\ntomate\ncornichon\nfromage\n' > burger.txt
git status
git add burger.txt; git status; git diff --cached
git commit -m "Ajout burger.txt"

etape "5 : diff vs diff --cached"
echo oignon >> burger.txt; git diff
git add burger.txt; git diff --cached
git commit -m "Ajout oignon dans burger"

etape "6 : commits atomiques"
printf 'saucisse\npain\nmoutarde\n' > hot_dog.txt; save hot_dog.txt "Ajout hot_dog.txt"
printf 'baguette\njambon\nbeurre\n' > jambon_beurre.txt; save jambon_beurre.txt "Ajout jambon_beurre.txt"
echo ketchup >> hot_dog.txt; save hot_dog.txt "Ajout ketchup dans hot_dog"
echo cornichon >> jambon_beurre.txt; save jambon_beurre.txt "Ajout cornichon dans jambon_beurre"

etape "7 : historique"
git log --graph --pretty=short

etape "8 : unstage puis annulation"
echo pickles >> burger.txt; git add burger.txt; git status
git reset burger.txt; git status
git checkout -- burger.txt; git status

etape "9-10 : voyage dans le temps"
git checkout "$(git rev-parse HEAD~3)"
git status; git log --oneline; git log --oneline --all
git checkout master; git status
cd "$BASE"

if [ -n "$GH" ]; then
  URL="${TP_URL:-git@github.com:$GH/TP_GiT.git}"
  etape "11-14 : TP_GiT, commits et push"
  git clone "$URL" TP_GiT; cd TP_GiT; git symbolic-ref HEAD refs/heads/master; ident
  echo "Dépôt utilisé pour le TP_Git du cours." > description.txt
  git add description.txt
  git commit   # ouvre l'editeur : ecrire un message, enregistrer, fermer
  echo "Nom : $NOM" >> description.txt; save description.txt "deuxième revision"
  git push origin master

  etape "15-16 : seconde copie, pull, restauration"
  mkdir "$BASE/tmp"; cd "$BASE/tmp"
  git clone -b master "$URL" TP_GiT; cd TP_GiT; git log --oneline
  git pull
  rm -f description.txt; git checkout -- description.txt; git status
  cd "$BASE"
else
  echo "Pas d'identifiant GitHub : etapes 11 a 16 ignorees."
fi

etape "17-18 : depot cc, branche fr-main, merge"
git clone https://github.com/lachgar/cc.git; cd cc; ident
git remote -v; git log --oneline --max-count=10
git branch; git branch fr-main; git checkout fr-main; git branch
F=src/java/test/Test.java
ecrire(){ { printf 'package test;\n\npublic class Test {\n'; printf '%b' "$1"; printf '}\n'; } > "$F"; }
main(){ ecrire "    public static void main(String[] args) {\n$1    }\n"; }
P1='        System.out.println("1");\\n'
P2='        System.out.println("2");\\n'
P3='        System.out.println("3");\\n'
# Test.java contient deja main et les println : on repart d'une classe vide
ecrire "";            save "$F" "Vide la classe Test"
main "";              save "$F" "Ajout méthode main"
main "$P1";           save "$F" "Affiche 1"
main "$P1$P2";        save "$F" "Affiche 2"
main "$P1$P2$P3";     save "$F" "Affiche 3"
git log --oneline --max-count=5
if command -v javac >/dev/null; then
  mkdir -p "$BASE/classes"; javac -d "$BASE/classes" "$F"; java -cp "$BASE/classes" test.Test
fi
git checkout master
git merge --no-ff fr-main -m "Merge de fr-main dans master"
git log --graph --pretty=short --max-count=8

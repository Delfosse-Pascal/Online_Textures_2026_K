@echo off
setlocal enabledelayedexpansion
set "fichier_txt=fichier.txt"

:: Vérifier que le fichier texte existe
if not exist "%fichier_txt%" (
    echo Le fichier %fichier_txt% n'existe pas dans ce dossier.
    pause
    exit /b 1
)

:: Créer une liste temporaire des images pour compter précisément
set "temp_list=temp_images_list.txt"
if exist "%temp_list%" del "%temp_list%"

:: Lister toutes les images (minuscules et majuscules) dans le fichier temporaire
dir /b *.png *.gif *.jpg *.jpeg *.PNG *.GIF *.JPG *.JPEG 2>nul > "%temp_list%"

:: Compter le nombre réel d'images
set "nb_images=0"
if exist "%temp_list%" (
    for /f %%i in ("%temp_list%") do set /a "nb_images+=1"
)

if %nb_images%==0 (
    echo Aucune image trouvée dans ce dossier.
    if exist "%temp_list%" del "%temp_list%"
    pause
    exit /b 1
)

:: Compter le nombre de lignes dans le fichier texte
set "nb_lignes=0"
for /f "usebackq delims=" %%l in ("%fichier_txt%") do (
    set "ligne=%%l"
    :: Ne compter que les lignes non vides
    if "!ligne!" neq "" set /a "nb_lignes+=1"
)

echo Trouvé: %nb_images% images et %nb_lignes% noms dans le fichier texte.

:: Vérifier qu'il y a assez de noms pour toutes les images
if %nb_lignes% lss %nb_images% (
    echo ATTENTION: Il n'y a que %nb_lignes% noms dans %fichier_txt% pour %nb_images% images.
    echo Vérifiez votre fichier %fichier_txt% - il pourrait y avoir des lignes vides.
    if exist "%temp_list%" del "%temp_list%"
    pause
    exit /b 1
)

echo.
echo Début du renommage de %nb_images% images...
echo.

:: Créer des tableaux pour stocker les noms de fichiers et les nouveaux noms
set "compteur_fichiers=0"
for /f "usebackq delims=" %%f in ("%temp_list%") do (
    set /a "compteur_fichiers+=1"
    set "fichier[!compteur_fichiers!]=%%f"
)

set "compteur_noms=0"
for /f "usebackq delims=" %%l in ("%fichier_txt%") do (
    set "ligne=%%l"
    
    :: Ne traiter que les lignes non vides
    if "!ligne!" neq "" (
        set /a "compteur_noms+=1"
        
        :: Nettoyer le nom (supprimer les espaces en début/fin)
        for /f "tokens=*" %%a in ("!ligne!") do set "ligne=%%a"
        
        :: Supprimer les extensions si elles existent
        set "nom_propre=!ligne!"
        for %%e in (.png .gif .jpg .jpeg .PNG .GIF .JPG .JPEG) do (
            set "nom_propre=!nom_propre:%%e=!"
        )
        
        set "nouveau_nom[!compteur_noms!]=!nom_propre!"
    )
)

echo Fichiers à renommer: %compteur_fichiers%
echo Noms disponibles: %compteur_noms%
echo.

:: Renommer chaque fichier
for /l %%i in (1,1,%compteur_fichiers%) do (
    if defined fichier[%%i] if defined nouveau_nom[%%i] (
        set "fichier_actuel=!fichier[%%i]!"
        set "nom_nouveau=!nouveau_nom[%%i]!"
        
        :: Obtenir l'extension du fichier original
        for %%f in ("!fichier_actuel!") do set "extension=%%~xf"
        
        :: Construire le nom final
        set "nom_final=!nom_nouveau!!extension!"
        
        :: Vérifier que le nouveau nom n'est pas vide
        if "!nom_nouveau!" neq "" (
            echo [%%i/%compteur_fichiers%] !fichier_actuel! --^> !nom_final!
            
            :: Vérifier si le fichier de destination existe déjà
            if exist "!nom_final!" (
                echo   ^> ATTENTION: Le fichier !nom_final! existe déjà, ajout d'un suffixe
                set "compteur_suffixe=1"
                :boucle_suffixe
                set "nom_avec_suffixe=!nom_nouveau!_!compteur_suffixe!!extension!"
                if exist "!nom_avec_suffixe!" (
                    set /a "compteur_suffixe+=1"
                    goto :boucle_suffixe
                )
                set "nom_final=!nom_avec_suffixe!"
                echo   ^> Nouveau nom: !nom_final!
            )
            
            :: Effectuer le renommage
            ren "!fichier_actuel!" "!nom_final!" 2>nul
            if !errorlevel! equ 0 (
                echo   ^> OK: Renommé avec succès
            ) else (
                echo   ^> ERREUR: Échec du renommage
            )
        ) else (
            echo [%%i/%compteur_fichiers%] ERREUR: Nom vide pour !fichier_actuel!
        )
    )
)

:: Nettoyer
if exist "%temp_list%" del "%temp_list%"

echo.
echo Renommage terminé.
pause
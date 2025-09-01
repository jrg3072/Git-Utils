#!/bin/bash

log_info(){
    local commit_input="$1" 
    log_dir=$(xdg-user-dir DOCUMENTS)/git-logs
    mkdir -p "$log_dir"
    log_file="$log_dir/commits.log"
    now=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$now] Commit realizado sobre el proyecto $(pwd) → $commit_input" >> "$log_file"
}

if ! status=$(git status --porcelain 2>/dev/null); then
    echo "⚠️⚠️ ERROR: Ocurrió un error inesperado o no se trata de un repositorio Git ⚠️⚠️"
    exit 1
elif [ -z "$status" ]; then
    echo "Working tree limpia (nada que commitear)"
    exit 0
else
    echo -e "[[ Commits Pendientes ]]\n"
    git status --porcelain
        while read -p "¿Desea pushear los commits disponibles? (Y/N): " commit_YN; do
            if [[ "$commit_YN" == "Y" ]] || [[ "$commit_YN" == "y" ]]; then
                log_status=$(git status --porcelain 2>/dev/null)
                read -p "Introduzca la descripción de los cambios: " commit_input
                git add .
                git commit -m "$commit_input"
                while read -p "Desea confirmar los cambios? (Y/N): " confirm; do
                    if [[ "$confirm" == "Y" ]] || [[ "$confirm" == "y" ]]; then
                        while read -p "Crear un registro? (Y/N): " log_confirm; do
                            if [[ "$log_confirm" == "Y" ]] || [[ "$log_confirm" == "y" ]]; then
                                git push origin
                                log_info "$commit_input"
                                echo -e "Cambios realizados y actualizados con éxito\n"
                                exit 0
                                break
                            elif [[ "$log_confirm" == "N" ]] || [[ "$log_confirm" == "n" ]]; then
                                git push origin
                                echo -e "Cambios realizados y actualizados con éxito\n"
                                exit 0
                                break
                            else
                                echo -e "ERROR: Opción no disponible\n"
                                continue
                            fi
                        done
                    elif [[ "$confirm" == "N" ]] || [[ "$confirm" == "n" ]]; then
                        git reset HEAD~1 #--hard #--soft
                        echo -e "Cambios no realizados. Estableciendo último commit...\n"
                        exit 0
                        break   
                    else
                        echo -e "ERROR: Opción no disponible\n"
                        continue
                    fi
                done
            elif [[ "$commit_YN" == "N" ]] || [[ "$commit_YN" == "n" ]]; then
                echo -e "Saliendo...\n"
                break
            else
                echo -e "ERROR: Opción no disponible\n"
                continue
            fi
        done
fi
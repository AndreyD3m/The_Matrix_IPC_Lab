#!/bin/bash

# Защита от SIGTERM
trap 'echo "Выключаюсь по SIGTERM";exit 0' SIGTERM

MODE=$1
PIPE_FILE="/tmp/ipc_pipe"
SHM_FILE="/dev/shm/ipc_shm"
SOCK_FILE="/tmp/ipc_sock"

echo "Запущен в режиме: $MODE"

while true; do
	MESSAGE="Ping [$(date +%T)]"

	case "$MODE" in
		"pipe")
			# Если читателя нет, эта строка ЗАБЛОКИРУЕТ скрипт (он уйдет в состояние S)
			echo "$MESSAGE" > "$PIPE_FILE"
			;;
		"sock")
			echo "=== Producer (Клиент) запущен ==="
        
        # Ждем, пока Consumer создаст пайпы
        while [ ! -p /tmp/sock_in ]; do sleep 1; done

        # Открываем пайпы
        exec 3<> /tmp/sock_in
        exec 4<> /tmp/sock_out

        while true; do
            MSG="Ping [$(date +%T)]"
            
            # Отправляем сообщение
            echo "$MSG" >&3
            
            # Читаем ответ
            if read -r RESPONSE <&4; then
                echo "Я отправил: $MSG"
                echo ">>> Получил ответ: $RESPONSE"
                echo "---"
            fi
            
            sleep 3
        done
        ;;
		"shm")
			# Пишем прямо в RAM
			echo "$MESSAGE" > "$SHM_FILE"
			;;
		*)
			echo "Ошибка: укажи pipe, sock или shm"
			exit 1
			;;
	esac


	sleep 3
done

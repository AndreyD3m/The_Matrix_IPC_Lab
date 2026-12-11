#!/bin/bash

# Защита от SIGTERM
trap 'echo "Выключаюсь по SIGTERM"; exit 0' SIGTERM

MODE=$1
PIPE_FILE="/tmp/ipc_pipe"
SHM_FILE="/dev/shm/ipc_shm"
SOCK_FILE="/tmp/ipc_sock"

echo "Запущен в режиме: $MODE"

case "$MODE" in
	"shm")
		# Читаем файл из RAM. Так как Producer перезаписывает его, мы будем видеть только последнее сообщение.
		# Читаем в бесконечном цикле
		while true; do
           		 if [ -f "$SHM_FILE" ]; then
                		MESSAGE=$(cat "$SHM_FILE")
                		echo "Consumer прочитал из RAM: $MESSAGE"
            		 fi
            		 sleep 3
        	done
        	;;
    	"pipe")
        	# Читаем из FIFO. Команда read будет ЖДАТЬ, пока Producer что-то напишет (процесс уйдет в сон 'S')
        	while read line < "$PIPE_FILE"; do
           		 echo "Consumer прочитал из PIPE: $line"
        	done
        	;;
    	"sock")
		rm -f /tmp/sock_in /tmp/sock_out
        mkfifo /tmp/sock_in /tmp/sock_out

        echo "=== Consumer (Сервер) запущен и слушает ==="
        
        # Открываем пайпы на чтение и запись, чтобы они не закрывались
        exec 3<> /tmp/sock_in
        exec 4<> /tmp/sock_out

        while true; do
            # Читаем из входящего пайпа
            if read -r INCOMING <&3; then
                echo "<<< Consumer получил: $INCOMING"
                
                # Отвечаем во второй пайп
                RESPONSE="Привет! Получил '$INCOMING' в $(date +%T)"
                echo "$RESPONSE" >&4
            fi
        done
        ;;
    	*)
        	echo "Ошибка: укажи pipe, sock или shm"
        	exit 1
        	;;
esac

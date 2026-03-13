# task1 

```bash
awk '{ip[$1]+=$10} END {for(i in ip) print ip[i] " bytes for " i}' access.log
```

---

# task2

```bash
lsof -i TCP -s TCP:ESTABLISHED
```

# task3

## Причина недоступности сервиса:

Сервис стал недоступен из-за **перегрузки соединений MySQL и взрывного роста кэша потоков (thread cache)**. В 12:40 произошел резкий скачок количества одновременных соединений с 527 до 3000, что вызвало катастрофическое увеличение кэша потоков с 38 до 6720 потоков. Такое огромное количество потоков перегрузило сервер, так как процессор тратил больше времени на переключение контекста между потоками, чем на фактическую обработку запросов.

Одной из основных причин этой ситуации является то, что **старые потоки не переиспользуются, а создаются новые для каждого соединения**. Это указывает на **некорректную конфигурацию приложения** (например, отсутствие пула соединений или неправильные настройки thread_cache_size).

## Время недоступности:

**12:40 – 13:30 (50 минут)**

# task4

```dockerfile
# Исходный Dockerfile
FROM ubuntu:latest
MAINTAINER MyCompany
COPY . /var/www/html
RUN apt-get update -y
RUN apt-get install -y nginx
CMD ["nginx", "-g", "daemon off;"]
```

```dockerfile
# ИСПРАВЛЕННЫЙ Dockerfile
FROM ubuntu:22.04
# Проблема 1: тег "latest" непредсказуем - сборки будут отличаться со временем
# Проблема 2: "MAINTAINER" устарел (deprecated)
# Исправление: использовать конкретную версию и LABEL вместо MAINTAINER

LABEL maintainer="MyCompany"
# Исправление: LABEL - современный способ добавления метаданных

RUN apt-get update -y && \
    apt-get install -y nginx && \
    rm -rf /var/lib/apt/lists/*
# Проблема 3: отдельные RUN команды создают лишние слои
# Проблема 4: нет очистки после apt-get install (остаются файлы кэша)
# Исправление: объединить команды и очистить кэш apt в том же слое

COPY . /var/www/html
# Проблема 5: COPY . копирует всё (включая возможные чувствительные файлы, локальные конфиги, .git)
# Проблема 6: копирование до установки зависимостей пропускает оптимизацию кеширования
# Исправление: создать .dockerignore файл и изменить порядок для лучшего кеширования

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
# Эта часть правильная! 
```

**.dockerignore:**
```
.git
.gitignore
README.md
.DS_Store
*.log
.env
local.conf
```
# task5

Если Nginx перестал отвечать и пользователи не могут получить доступ к сайту, я предприму следующие шаги:

---

### 1. Быстрая проверка
```bash
ping website.com
curl -I website.com
```

---

### 2. Проверка статуса Nginx
```bash
ssh user@server
systemctl status nginx
# или
ps aux | grep nginx
```

---

### 3. Быстрый перезапуск
```bash
sudo systemctl restart nginx
systemctl status nginx
```

---

### 4. Проверка логов
```bash
sudo tail -f /var/log/nginx/error.log
sudo tail -f /var/log/nginx/access.log
```

---

### 5. Проверка ресурсов сервера
```bash
free -h        # память
df -h          # место на диске
top            # загрузка CPU
```

---

### 6. Если не работает
- Собрать информацию из логов
- Проверить недавние изменения
- Сообщить senior разработчику
- Откатить последние обновления

---

### 7. После восстановления
- Мониторить стабильность
- Задокументировать инцидент

# task6

```yaml
# 1. Deployment (для устойчивости и масштабирования)
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: my-app
  template:
    metadata:
      labels:
        app: my-app
    spec:
      containers:
      - name: my-app
        image: my-app-image
        ports:
        - containerPort: 80
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /
            port: 80
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /
            port: 80
          initialDelaySeconds: 5
          periodSeconds: 5
---
# 2. Service (для доступа внутри кластера)
apiVersion: v1
kind: Service
metadata:
  name: my-app-service
spec:
  selector:
    app: my-app
  ports:
  - port: 80
    targetPort: 80
  type: ClusterIP
---
# 3. Ingress (для доступа снаружи)
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: my-app-ingress
spec:
  rules:
  - host: my-app.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: my-app-service
            port:
              number: 80
```

**Команды для развертывания:**
```bash
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
kubectl apply -f ingress.yaml
```

# task7

### 1. Уточнить у заказчика
- Что именно не работает?
- Какая ошибка появляется?
- Когда началось?
- Что делали перед этим?

### 2. Проверить самому
```bash
ping site.com
curl -I site.com
```
Проверить с телефона или другого интернета.

### 3. Зайти на сервер
```bash
ssh user@server
htop           # нагрузка CPU
df -h          # место на диске
free -h        # память
dmesg | tail   # ошибки ядра
```

### 4. Проверить логи
```bash
tail -f /var/log/nginx/error.log
tail -f /var/log/nginx/access.log
journalctl -xe
```

### 5. Проверить сервисы
```bash
systemctl status nginx
systemctl status postgresql
systemctl status php-fpm
```

### 6. Проверить недавние изменения
```bash
git log -5
ls -lt /var/www/
grep sudo /var/log/auth.log
```

### 7. Сообщить заказчику
- "Проверяю проблему"
- "Нашел причину, исправляю"
- "Готово, проверьте"
- "Напишу позже, почему произошло"

### 8. После исправления
- Задокументировать инцидент
- Найти корневую причину
- Добавить мониторинг
- Обновить документацию
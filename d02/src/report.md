## Part 1. Инструмент ipcalc

### 1.1. Сети и маски

#### 1.1.1 Определение адреса сети

Команда:

```bash
ipcalc 192.167.38.54/13
```

Результат:

* Адрес сети: 192.160.0.0
* Широковещательный адрес: 192.167.255.255

![Результат работы команды ipcalc для сети 192.167.38.54/13](images/part_1/image.png)
Результат работы команды ipcalc для сети 192.167.38.54/13

---

#### 1.1.2 Перевод масок

Маска 255.255.255.0:

* Префиксная запись: /24
* Двоичная запись: 11111111.11111111.11111111.00000000

Маска /15:

* Обычная запись: 255.254.0.0
* Двоичная запись: 11111111.11111110.00000000.00000000

Маска 11111111.11111111.11111111.11110000:

* Обычная запись: 255.255.255.240
* Префиксная запись: /28

---

#### 1.1.3 Минимальный и максимальный хост

Для IP-адреса 12.167.38.4:

При маске /8:

* Минимальный хост: 12.0.0.1
* Максимальный хост: 12.255.255.254

При маске 255.255.0.0:

* Минимальный хост: 12.167.0.1
* Максимальный хост: 12.167.255.254

При маске 255.255.254.0:

* Минимальный хост: 12.167.38.1
* Максимальный хост: 12.167.39.254

При маске /4:

* Минимальный хост: 0.0.0.1
* Максимальный хост: 15.255.255.254

---

### 1.2. localhost

Команда:

```bash
ping -c 3 localhost
```

Результат:

* Пакеты успешно отправлены и получены
* Потерь пакетов нет (0%)

![Проверка доступности localhost](images/part_1/image2.jpg)

---

Определение доступности localhost:

К localhost относятся адреса диапазона 127.0.0.0/8.

* 194.34.23.100 — не относится к localhost
* 127.0.0.2 — относится к localhost
* 127.1.0.1 — относится к localhost
* 128.0.0.1 — не относится к localhost

---

### 1.3. Диапазоны и сегменты сетей

#### 1.3.1 Публичные и частные IP-адреса

Частные диапазоны:

* 10.0.0.0/8
* 172.16.0.0/12
* 192.168.0.0/16

Разбор адресов:

Частные:

* 10.0.0.45
* 192.168.4.2
* 172.20.250.4
* 172.16.255.255
* 10.10.10.10

Публичные:

* 134.43.0.2
* 172.0.2.1
* 192.172.0.1
* 172.68.0.2
* 192.169.168.1

---

#### 1.3.2 Возможные адреса шлюза

Сеть: 10.10.0.0/18

Диапазон адресов:

* от 10.10.0.1 до 10.10.63.254

Возможные адреса шлюза:

* 10.10.0.2
* 10.10.10.10
* 10.10.1.255

---
## Part 2. Статическая маршрутизация между двумя машинами

### 2.1. Настройка IP-адресов

#### Просмотр сетевых интерфейсов

Команда:

```bash
ip a
```

Результат:

* На обеих машинах обнаружен интерфейс `enp0s3`
* Интерфейс используется для внутренней сети

![Вывод команды ip a на ws1](images/part_2/img1.jpg)  
Вывод команды ip a на ws1 и ws2


---

#### Настройка IP-адреса на ws1

Команда:

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Содержимое файла:

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: no
      addresses:
        - 192.168.100.10/16
```

![Настройка netplan на ws1](images/part_2/net1.jpg)  
Настройка netplan на ws1

---

#### Настройка IP-адреса на ws2

Команда:

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Содержимое файла:

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: no
      addresses:
        - 172.24.116.8/12
```

![Настройка netplan на ws2](images/part_2/net2.jpg)   
Настройка netplan на ws2

---

#### Применение настроек

```bash
sudo netplan apply
```

![Применение netplan](images/part_2/apply.jpg)

---

### 2.1. Добавление статического маршрута вручную

#### Добавление маршрута на ws1

```bash
sudo ip route add 172.16.0.0/12 dev enp0s3
```

#### Добавление маршрута на ws2

```bash
sudo ip route add 192.168.0.0/16 dev enp0s3
```
![Таблица маршрутизации ws1](images/part_2/add.jpg)
Добавление маршуртов на ws1 и ws2  

---

#### Проверка соединения

ws1 → ws2:

```bash
ping -c 4 172.24.116.8
```

ws2 → ws1:

```bash
ping -c 4 192.168.100.10
```


![Ping](images/part_2/check1.jpg)  
Ping ws2 → ws1 и ping ws1→ws2

---

### 2.2. Добавление статического маршрута с сохранением

#### Настройка netplan на ws1

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: no
      addresses:
        - 192.168.100.10/16
      routes:
        - to: 172.16.0.0/12
          scope: link
```

---

#### Настройка netplan на ws2

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: no
      addresses:
        - 172.24.116.8/12
      routes:
        - to: 192.168.0.0/16
          scope: link
```

![Netplan с маршрутом на ws2](images/part_2/nets.jpg)  
Netplan для ws1 и ws2

---

#### Применение настроек

```bash
sudo netplan apply
```

---

#### Перезагрузка

```bash
sudo reboot
```


---

#### Проверка соединения после перезагрузки

```bash
ping -c 4 172.24.116.8
ping -c 4 192.168.100.10
```

![Ping после перезагрузки](images/part_2/ping.jpg)  
Ping после перезагрузки

---
## Part 3. Утилита iperf3

### 3.1. Скорость соединения

Перевод единиц скорости:

8 Mbps → MB/s:

8 / 8 = 1 MB/s

Ответ: 1 MB/s
  - `8 Mbps` → `1 MB/s` 
---

100 MB/s → Kbps:

100 × 1000 × 8 = 800000 Kbps

Ответ: 800000 Kbps

  - `100 MB/s` → `800 000 Kbps` 


---

1 Gbps → Mbps:
  - `1 Gbps` → `1000 Mbps` (1 Gbit/s = 1000 Mbit/s).

Ответ: 1000 Mbps

---

### 3.2. Утилита iperf3

Для измерения скорости соединения между ws1 и ws2 используется утилита iperf3.

На машине ws1 запускаем сервер:

```bash
iperf3 -s
```

---

На машине ws2 запускаем клиент:

```bash
iperf3 -c 192.168.100.10
```

![Запуск iperf3 клиента на ws2](images/part_3/conn.jpg)

---

Результат:

В ходе тестирования было установлено соединение между машинами ws1 и ws2.  
Передача данных прошла успешно, потерь пакетов нет.  

Средняя скорость передачи составила 2,54 Gb/sec.
## Part 4. Сетевой экран

### 4.1. Утилита iptables

#### Создание файла firewall.sh на ws1

Команда:

```bash
sudo nano /etc/firewall.sh
```

Содержимое файла:

```bash
#!/bin/sh

iptables -F
iptables -X

iptables -A INPUT -p tcp --dport 22 -j ACCEPT
iptables -A INPUT -p tcp --dport 80 -j ACCEPT

iptables -A OUTPUT -p icmp --icmp-type echo-reply -j DROP
iptables -A OUTPUT -p icmp --icmp-type echo-reply -j ACCEPT
```

![Содержимое файла firewall.sh на ws1](images/part_4/nanows1.jpg)  
Содержимое файла firewall.sh на ws1

---

#### Создание файла firewall.sh на ws2

Команда:

```bash
sudo nano /etc/firewall.sh
```

Содержимое файла:

```bash
#!/bin/sh

iptables -F
iptables -X

iptables -A INPUT -p tcp --dport 22 -j ACCEPT
iptables -A INPUT -p tcp --dport 80 -j ACCEPT

iptables -A OUTPUT -p icmp --icmp-type echo-reply -j ACCEPT
iptables -A OUTPUT -p icmp --icmp-type echo-reply -j DROP
```

![Содержимое файла firewall.sh на ws2](images/part_4/nanows2.jpg)
Содержимое файла firewall.sh на ws2

---

#### Запуск скрипта на ws1

Команды:

```bash
sudo chmod +x /etc/firewall.sh
sudo /etc/firewall.sh
```

![Запуск firewall.sh на ws1](images/part_4/run1.jpg)  
Запуск firewall.sh на ws1

---

#### Запуск скрипта на ws2

Команды:

```bash
sudo chmod +x /etc/firewall.sh
sudo /etc/firewall.sh
```

![Запуск firewall.sh на ws2](images/part_4/run2.jpg)  
Запуск firewall.sh на ws2

---

#### Разница между стратегиями

На ws1 сначала добавляется запрещающее правило для `echo-reply`, а затем разрешающее.  
Так как iptables обрабатывает правила сверху вниз, первым срабатывает запрещающее правило, поэтому ответы на ping блокируются.

На ws2 сначала добавляется разрешающее правило для `echo-reply`, а затем запрещающее.  
Первым срабатывает разрешающее правило, поэтому ответы на ping проходят, и машина продолжает отвечать на ping.

---

### 4.2. Утилита nmap

#### Проверка доступности машин через ping

Команды:

```bash
ping -c 4 192.168.100.10
ping -c 4 172.24.116.8
```

В результате определяется машина, которая не отвечает на ping.

![Проверка ping](images/part_4/ping.jpg)  
Проверка доступности машин через ping

---

#### Проверка хоста через nmap

Команда:

```bash
nmap 192.168.100.10
```

или

```bash
nmap 172.24.116.8
```

В выводе должно присутствовать сообщение:

```text
Host is up
```

![Проверка хоста через nmap](images/part_4/nmap.jpg)  
Проверка хоста через nmap

## Part 5. Статическая маршрутизация сети

### 5.1. Настройка адресов машин

Конфигурация сети выполняется в файле:

```bash
/etc/netplan/00-installer-config.yaml
```

---

#### ws11

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0:
      addresses:
        - 10.10.0.2/18
```

![Конфигурация ws11](images/part_5/netws11.png)

---

#### r1

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0:
      addresses:
        - 10.10.0.1/18
    eth1:
      addresses:
        - 10.100.0.11/16
```

![Конфигурация r1](images/part_5/netr1.png)

---

#### r2

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0s3:
      addresses:
        - 10.100.0.12/16
    eth0s8:
      addresses:
        - 10.20.0.1/26
```

![Конфигурация r2](images/part_5/netr2.png)

---

#### ws21

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0:
      addresses:
        - 10.20.0.10/26
```

![Конфигурация ws21](images/part_5/netws21.png)

---

#### ws22

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0:
      addresses:
        - 10.20.0.20/26
```

![Конфигурация ws22](images/part_5/netws22.png)

---

Применение конфигурации:

```bash
sudo netplan apply
```

Проверка:

```bash
ip -4 a
```

![Проверка IP](images/part_5/applyr1.png)
![Проверка IP](images/part_5/applyr2.png)
![Проверка IP](images/part_5/applyws11.png)
![Проверка IP](images/part_5/applyws21.png)
![Проверка IP](images/part_5/applyws22.png)
---

Проверка соединения:

```bash
ping -c 3 10.20.0.20
ping -c 3 10.10.0.1
```

![Пинг](images/part_5/ping1.png)
![Пинг](images/part_5/ping2.png)

---

### 5.2. Включение переадресации IP

Временное включение:

```bash
sysctl -w net.ipv4.ip_forward=1
```

![ip_forward временно](images/part_5/temp1.png)
![ip_forward временно](images/part_5/temp2.png)

---

Постоянное включение:

Файл:

```bash
/etc/sysctl.conf
```

Добавлено:

```bash
net.ipv4.ip_forward = 1
```

![ip_forward постоянно](images/part_5/nottemp.png)

---

### 5.3. Установка маршрута по умолчанию

Для рабочих станций добавляется шлюз:

#### ws11

```yaml
routes:
  - to: default
    via: 10.10.0.1
```

#### ws21 и ws22

```yaml
routes:
  - to: default
    via: 10.20.0.1
```

![Маршруты](images/part_5/ipws11.png)
![Маршруты](images/part_5/ipir1.png)
![Маршруты](images/part_5/ipir2.png)
---


Проверка tcpdump:

```bash
tcpdump -tn -i eth0
```

![tcpdump](images/part_5/tcpdump.png)

---

### 5.4. Добавление статических маршрутов

#### r1

```yaml
routes:
  - to: 10.20.0.0/26
    via: 10.100.0.12
```
![Статические маршруты](images/part_5/specr1.png)
---

#### r2

```yaml
routes:
  - to: 10.10.0.0/18
    via: 10.100.0.11
```
![Статические маршруты](images/part_5/specr2.png)



---

Проверка:

```bash
ip r
```

![таблица маршрутов](images/part_5/r1ipr.png)
![таблица маршрутов](images/part_5/r2ipr.png)

---

Команды:

```bash
ip r list 10.10.0.0/18
ip r list 0.0.0.0/0
```

![ip r list](images/part_5/ws11ipr.png)

---

Объяснение:

Маршрут для сети 10.10.0.0/18 выбран, так как он более специфичный (имеет более длинную маску), чем маршрут по умолчанию 0.0.0.0/0.

---

### 5.5. Построение списка маршрутизаторов

Команда:

```bash
traceroute 10.20.0.10
```
- На маршрутизаторе `r1` выполнен перехват сетевого трафика, а с рабочей станции `ws11` запущена утилита `traceroute` до узла `ws21`, в результате чего получен список маршрутизаторов, через которые проходит пакет.

- **Принцип работы утилиты traceroute**:
  - Утилита отправляет пакеты с постепенно увеличивающимся значением TTL (Time To Live).
  - Каждый маршрутизатор уменьшает значение TTL на единицу.
  - Когда TTL достигает нуля, маршрутизатор отбрасывает пакет и отправляет ICMP-сообщение типа `Time Exceeded`.
  - По последовательности полученных ICMP-ответов определяется маршрут прохождения пакетов от источника к получателю.
  - В выводе `tcpdump` на маршрутизаторе `r1` наблюдаются ICMP-пакеты с различными значениями TTL, а также ответы `Time Exceeded`, что подтверждает корректную работу механизма traceroute. То есть, Traceroute использует пакеты с увеличивающимся TTL. Каждый маршрутизатор уменьшает TTL на 1. Когда TTL становится равным нулю, маршрутизатор отправляет ICMP сообщение, что позволяет определить путь пакета.

![traceroute](images/part_5/trace.png)
---

Команда:

```bash
tcpdump -tnv -i eth0
```

![tcpdump traceroute](images/part_5/trace2.png)


---

### 5.6. Использование протокола ICMP

Команда:

```bash
tcpdump -n -i eth0s3 icmp
```
![icmp](images/part_5/tcdumpp.png)

Пинг:

```bash
ping -c 1 10.30.0.111
```

![icmp](images/part_5/pingloss.png)

---

Вывод:

При обращении к несуществующему адресу маршрутизатор генерирует ICMP сообщение, что подтверждает использование протокола ICMP в маршрутизации.

## Часть 6. Динамическая настройка IP с помощью DHCP

### 6.1. Настройка DHCP-сервера на r2

На маршрутизаторе `r2` была настроена служба DHCP путём редактирования файла:

```
/etc/dhcp/dhcpd.conf
```

```bash
subnet 10.100.0.0 netmask 255.255.0.0 {}

subnet 10.20.0.0 netmask 255.255.255.192 {
    range 10.20.0.2 10.20.0.50;
    option routers 10.20.0.1;
    option domain-name-servers 10.20.0.1;
}
```

- ![Конфигурация DHCP на r2](images/part_6/conf.png)
- ![Конфигурация DHCP на r2](images/part_6/servconf.png)
---

В файле `/etc/resolv.conf` был указан DNS-сервер:

```bash
nameserver 8.8.8.8
```

- ![Файл resolv.conf](images/part_6/resolv.png)

---

Перезапуск службы DHCP:

```bash
sudo systemctl restart isc-dhcp-server
```

- ![Перезапуск DHCP-сервера](images/part_6/restart.png)
---

### 6.2. Проверка получения IP-адреса (ws21)

После перезагрузки `ws21`:

```bash
ip a
```

- ![Получение IP ws21](images/part_6/ipa.png)

---

Проверка связи:

```bash
ping 10.20.0.20
```

- ![Ping ws22 с ws21](images/part_6/ping.png)

---

### 6.3. Настройка DHCP-клиента на ws11

```yaml
ethernets:
  enp0s3:
    dhcp4: true
    macaddress: 10:10:10:10:10:BA
```

- ![Netplan ws11 DHCP](images/part_6/ws11conf.png)

---

### 6.4. Настройка DHCP на r1 (привязка MAC)

```bash
subnet 10.10.0.0 netmask 255.255.192.0 {
    host ws11 {
        hardware ethernet 10:10:10:10:10:BA;
        fixed-address 10.10.0.2;
    }
}
```

- ![DHCP конфигурация r1](images/part_6/r1conf.png)
- ![DHCP конфигурация r1](images/part_6/rr1conf.png)
---

Перезапуск службы:

```bash
sudo systemctl restart isc-dhcp-server
```

- ![Перезапуск DHCP r1](images/part_6/dhcpreb.png)
 - ![Проверка IP-адреса ws11 ](images/part_6/ipcheck.png)
---

### 6.5. Обновление IP-адреса (ws21)

  - На `ws21` показан текущий IP-адрес, полученный по DHCP, после запрошено его обновление. Также приложен скрин проверки связи с `ws22`.

- ![Конфиг ws21](images/part_6/ws21conf.png)
- ![IP обновление](images/part_6/ipchange.png)
- ![Связь ws21 и ws22](images/part_6/ws21ws21.png)

---

### 6.6. Использованные опции DHCP

- `range` — диапазон IP-адресов  
- `option routers` — шлюз  
- `option domain-name-servers` — DNS  
- `host` — описание клиента  
- `hardware ethernet` — MAC  
- `fixed-address` — фиксированный IP  

---
## Часть 7. NAT

### 7.1. Настройка Apache-сервера

На машинах `ws22` и `r1` был изменён файл:

```
/etc/apache2/ports.conf
```

Строка:

```bash
Listen 80
```

была заменена на:

```bash
Listen 0.0.0.0:80
```

Это позволяет веб-серверу принимать соединения не только с localhost, но и из сети.

- ![Изменение ports.conf ws22](images/part_7/ws22change.png)
- ![Изменение ports.conf r1](images/part_7/r1change.png)
---

Запуск Apache-сервера:

```bash
sudo service apache2 start
```

- ![Запуск Apache ws22](images/part_7/ws22apache.png)
- ![Запуск Apache r1](images/part_7/r1apache.png)
---

### 7.2. Настройка firewall на r2 (блокировка трафика)

Создан файл `/etc/firewall.sh` со следующими правилами:

```bash
iptables -F
iptables -F -t nat
iptables --policy FORWARD DROP
```
- ![firewall](images/part_7/firewall.png)
После запуска скрипта:

```bash
sudo chmod +x /etc/firewall.sh
sudo /etc/firewall.sh
```

- ![Запуск firewall](images/part_7/firewallon.png)

---

Проверка соединения:

```bash
ping -c 4 10.20.0.20
```

В результате пакеты не проходят, так как маршрутизация запрещена (FORWARD DROP).

- ![Ping не проходит](images/part_7/noping.png)

---

### 7.3. Разрешение ICMP

В файл добавлено правило:

```bash
iptables -A FORWARD -p icmp -j ACCEPT
```
- ![firewall](images/part_7/allow.png)
После повторного запуска firewall:

```bash
sudo /etc/firewall.sh
```
- ![повторный запуск](images/part_7/apply.png)
Проверка:


Теперь пакеты проходят, так как ICMP разрешён.

- ![Ping проходит](images/part_7/pack.png)

---

### 7.4. Настройка SNAT

Добавлено правило маскарадинга для сети за `r2` (10.20.0.0):

```bash
iptables -t nat -A POSTROUTING -s 10.20.0.0/26 -o eth0 -j MASQUERADE
```

Также разрешён проход уже установленных соединений:

```bash
iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -s 10.20.0.0/26 -j ACCEPT
```

- ![SNAT правило](images/part_7/snat.png)

---

### 7.5. Настройка DNAT

Добавлено правило перенаправления:

```bash
iptables -t nat -A PREROUTING -p tcp --dport 8080 -j DNAT --to-destination 10.20.0.10:80
```

Это означает, что при обращении к `r2:8080` трафик будет перенаправлен на веб-сервер `ws22`.

- ![DNAT правило](images/part_7/dnat.png)


---

### 7.6. Проверка SNAT

С машины `ws22` выполняется подключение к `r1`:

```bash
telnet 10.10.0.1 80
```

Соединение устанавливается успешно, так как SNAT подменяет адрес источника.

- ![Telnet SNAT](images/part_7/ws22snat.png)

---

### 7.7. Проверка DNAT

С машины `r1` выполняется подключение:

```bash
telnet 10.100.0.12 8080
```

Происходит перенаправление на `ws22`, где запущен Apache.

- ![Telnet DNAT](images/part_7/r1dnat.png)

---

Был отключен NAT в Virtual Box, ниже представлен результат перехвата сетевого трафика с использованием утилиты tcpdump.
Зафиксированы ICMP-пакеты, что подтверждает успешную передачу данных между узлами сети.
Также наблюдаются ARP-запросы, свидетельствующие о корректной работе механизма разрешения MAC-адресов.
Отсутствие потерянных пакетов (0 dropped) подтверждает стабильность соединения.

- ![Telnet DNAT](images/part_7/final.png)
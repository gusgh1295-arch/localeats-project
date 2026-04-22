#!/bin/bash

# ==========================================
# 1. 패키지 매니저(dnf) 잠금 방어 로직
# ==========================================
# 부팅 직후 OS 업데이트와 충돌하는 것을 방지하기 위해 dnf가 풀릴 때까지 기다립니다.
until dnf makecache; do
  echo "dnf가 잠겨있습니다. 5초 후 다시 시도합니다..."
  sleep 5
done

# ==========================================
# 2. 시스템 유저 생성
# ==========================================
id -u prometheus &>/dev/null || useradd --no-create-home --shell /bin/false prometheus

# ==========================================
# 3. 프로메테우스 바이너리 다운로드 및 설치
# ==========================================
cd /tmp
wget https://github.com/prometheus/prometheus/releases/download/v2.51.1/prometheus-2.51.1.linux-amd64.tar.gz
tar xvfz prometheus-2.51.1.linux-amd64.tar.gz
cd prometheus-2.51.1.linux-amd64

mkdir -p /etc/prometheus
mkdir -p /var/lib/prometheus
cp prometheus promtool /usr/local/bin/
cp -r consoles console_libraries /etc/prometheus/

# ==========================================
# 4. 설정 파일 생성 (AWS EC2 Service Discovery 적용)
# ==========================================
# 이제 테라폼 변수(${app_private_ip})에 의존하지 않고 스스로 타겟을 찾습니다.
cat <<EOF > /etc/prometheus/prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'django-app-server'
    ec2_sd_configs:
      - region: ap-northeast-2
        port: 9100
    relabel_configs:
      # [1] Name 태그가 '-django-app'으로 끝나는 인스턴스만 수집 타겟으로 유지 (stage/prod 모두 호환)
      - source_labels: [__meta_ec2_tag_Name]
        regex: '.*-django-app'
        action: keep
      # [2] 프로메테우스 대시보드에서 인스턴스 IP 대신 Name 태그가 보이게 설정 (가독성 향상)
      - source_labels: [__meta_ec2_tag_Name]
        target_label: instance_name
      # [3] 인스턴스 ID도 메트릭에 포함
      - source_labels: [__meta_ec2_instance_id]
        target_label: instance_id
EOF

chown -R prometheus:prometheus /etc/prometheus /var/lib/prometheus
chown prometheus:prometheus /usr/local/bin/prometheus /usr/local/bin/promtool

# ==========================================
# 5. 프로메테우스 systemd 서비스 등록
# ==========================================
cat <<EOF > /etc/systemd/system/prometheus.service
[Unit]
Description=Prometheus
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/usr/local/bin/prometheus \\
    --config.file /etc/prometheus/prometheus.yml \\
    --storage.tsdb.path /var/lib/prometheus/ \\
    --web.console.templates=/etc/prometheus/consoles \\
    --web.console.libraries=/etc/prometheus/console_libraries

[Install]
WantedBy=multi-user.target
EOF

# ==========================================
# 6. 그라파나 설치 (공식 RPM 레포지토리 활용)
# ==========================================
cat <<EOF > /etc/yum.repos.d/grafana.repo
[grafana]
name=grafana
baseurl=https://rpm.grafana.com
repo_gpgcheck=1
enabled=1
gpgcheck=1
gpgkey=https://rpm.grafana.com/gpg.key
sslverify=1
sslcacert=/etc/pki/tls/certs/ca-bundle.crt
EOF

# 그라파나 설치 시에도 잠금 방어 적용
until dnf install -y grafana; do
  echo "그라파나 설치 중 dnf 잠금 발견, 5초 후 재시도..."
  sleep 5
done

# ==========================================
# 7. 모든 서비스 시작 및 활성화
# ==========================================
systemctl daemon-reload
systemctl enable --now prometheus
systemctl enable --now grafana-server
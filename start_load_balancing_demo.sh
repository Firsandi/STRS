#!/usr/bin/env bash
# ==============================================================================
# Script Demonstrasi Praktikum: Load Balancing Multi-Instance (Minggu 10)
# Kelompok 2 - Fasilkom UNEJ
# ==============================================================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

echo "=========================================================================="
echo "  DEMONSTRASI LOAD BALANCING (ROUND ROBIN MODULO) - KELOMPOK 2"
echo "  Registry (:8761) + API Gateway (:8000) + 2 Instance Apotek (:8102, :8105)"
echo "=========================================================================="
echo "Pilihan Tindakan:"
echo "1) Buka 4 Tab Terminal (Registry, Gateway, Apotek-8102, Apotek-8105)"
echo "2) Tes Live Rotasi Load Balancing di Terminal (Kirim 6 Request ke Gateway)"
echo "3) Bersihkan / Matikan Semua Service (:8761, :8000, :8102, :8105)"
echo "=========================================================================="
read -p "Pilih menu (1/2/3) [Default: 1]: " pilihan

pilihan=${pilihan:-1}

case $pilihan in
    1)
        echo -e "\n[*] Membuka 4 terminal layanan di tab gnome-terminal..."
        gnome-terminal --tab --title="1. Registry Server (:8761)" -- bash -c "cd '$PROJECT_DIR' && python3 arsip_tugas_lama/02_gateway_dan_discovery/discovery/registry_server.py; exec bash"
        sleep 0.8
        gnome-terminal --tab --title="2. Apotek Instance 1 (:8102)" -- bash -c "cd '$PROJECT_DIR' && python3 services/apotek_service.py 8102; exec bash"
        sleep 0.8
        gnome-terminal --tab --title="3. Apotek Instance 2 (:8105)" -- bash -c "cd '$PROJECT_DIR' && python3 services/apotek_service.py 8105; exec bash"
        sleep 0.8
        gnome-terminal --tab --title="4. API Gateway (:8000)" -- bash -c "cd '$PROJECT_DIR' && python3 arsip_tugas_lama/02_gateway_dan_discovery/python_gateway/gateway_discovery.py; exec bash"
        echo -e "\n[OK] 4 Layanan telah dibuka!"
        echo "  • Dashboard Eureka : http://localhost:8761"
        echo "  • Endpoint Gateway : http://localhost:8000/api/apotek/antrean"
        ;;
    2)
        echo -e "\n[*] Mengirim 6 request berturut-turut ke API Gateway (http://localhost:8000/api/apotek/antrean)...\n"
        for i in {1..6}; do
            resp=$(curl -s http://localhost:8000/api/apotek/antrean)
            handled=$(echo "$resp" | grep -o '"handled_by": *"[^"]*"' | cut -d'"' -f4)
            if [ -n "$handled" ]; then
                echo -e "Request #$i ➔ Dilayani oleh: \033[1;32m$handled\033[0m"
            else
                echo -e "Request #$i ➔ \033[1;31mGagal menghubungi Gateway (:8000)\033[0m (Pastikan service sudah jalan)"
            fi
            sleep 0.4
        done
        ;;
    3)
        echo -e "\n[*] Mematikan service di port 8761, 8000, 8102, 8105..."
        fuser -k 8761/tcp 8000/tcp 8102/tcp 8105/tcp 2>/dev/null
        echo "[OK] Seluruh port demo Load Balancing telah dibersihkan."
        ;;
    *)
        echo "Pilihan tidak valid."
        ;;
esac

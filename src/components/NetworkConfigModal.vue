/**
 * 内网服务配置弹窗
 * 管理本地内网 MQTT 服务（Aedes Broker）的启动/停止、WiFi热点配置、客户端连接状态
 */
<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import { t } from '@/i18n'

const emit = defineEmits<{
  close: []
}>()

const isClosing = ref(false)

const handleClose = () => {
  isClosing.value = true
  setTimeout(() => {
    emit('close')
  }, 200)
}

const ip = ref('127.0.0.1')
const esp32IP = ref('127.0.0.1')
const webPort = ref(8080)
const brokerRunning = ref(false)
const wsPort = ref(1853)
const tcpPort = ref(1883)
const clientCount = ref(0)
const accessUrl = ref('')
const loading = ref(false)
const errorMsg = ref('')
const isOffline = ref(false)
const hotspotStarted = ref(false)
const apInfo = ref<{ ssid: string; password: string; channel: number } | null>(null)
const currentWifiSSID = ref('')
const API_BASE = 'http://localhost:8080'

const fetchStatus = async () => {
  try {
    const res = await fetch(`${API_BASE}/api/status?_=${Date.now()}`, { cache: 'no-store' })
    const data = await res.json()
    ip.value = data.ip
    esp32IP.value = data.esp32IP || data.ip
    webPort.value = data.webPort
    brokerRunning.value = data.broker.running
    wsPort.value = data.broker.wsPort
    tcpPort.value = data.broker.tcpPort
    clientCount.value = data.broker.clients
    accessUrl.value = data.accessUrl
    isOffline.value = data.isOffline || false
    hotspotStarted.value = data.hotspotStarted || false
    apInfo.value = data.apInfo || null
    currentWifiSSID.value = data.currentWifiSSID || ''
    errorMsg.value = ''
  } catch {
    ip.value = '---.---.---'
    accessUrl.value = ''
    brokerRunning.value = false
    clientCount.value = 0
    isOffline.value = false
    hotspotStarted.value = false
    apInfo.value = null
    errorMsg.value = t('errConnectLocalService')
  }
}

const toggleBroker = async () => {
  loading.value = true
  errorMsg.value = ''
  try {
    if (brokerRunning.value) {
      const res = await fetch(`${API_BASE}/api/broker/stop`, { method: 'POST', cache: 'no-store' })
      const data = await res.json()
      if (data.success) {
        brokerRunning.value = false
        clientCount.value = 0
      } else {
        errorMsg.value = data.error || t('errStopFailed')
      }
    } else {
      const res = await fetch(`${API_BASE}/api/broker/start`, { method: 'POST', cache: 'no-store' })
      const data = await res.json()
      if (data.success) {
        brokerRunning.value = true
        if (data.ip) {
          ip.value = data.ip
          accessUrl.value = `http://${data.ip}:${webPort.value}`
        }
      } else {
        errorMsg.value = data.error || t('errStartFailed')
      }
    }
  } catch {
    errorMsg.value = t('errOperationFailed')
  } finally {
    loading.value = false
  }
}

let pollTimer: ReturnType<typeof setInterval> | null = null

onMounted(() => {
  fetchStatus()
  pollTimer = setInterval(fetchStatus, 1000)
})

onUnmounted(() => {
  if (pollTimer) {
    clearInterval(pollTimer)
    pollTimer = null
  }
})
</script>

<template>
  <div class="modal-overlay" :class="{ closing: isClosing }" @click.self="handleClose">
    <div class="modal-content">
      <div class="modal-header">
        <h2>{{ t('networkConfigTitle') }}</h2>
      </div>

      <div class="modal-body">
        <div v-if="errorMsg" class="error-msg">{{ errorMsg }}</div>

        <div class="info-tip" v-if="!brokerRunning">
          {{ t('networkToggleHintBefore') }}<span class="highlight">{{ t('slideAndClick') }}</span>{{ t('networkToggleHintAfter') }}
        </div>

        <div class="status-section">
          <div class="status-label">{{ t('brokerStatusLabel') }}</div>
          <div class="status-row">
            <span class="status-dot" :class="{ active: brokerRunning }"></span>
            <span>{{ brokerRunning ? t('brokerRunning') : t('brokerStopped') }}</span>
          </div>
          <div class="info-row">
            <span class="info-label">{{ t('tcpPortLabel') }}</span>
            <span class="info-value">{{ tcpPort }}</span>
          </div>
          <div class="info-row">
            <span class="info-label">{{ t('panelWsPortLabel') }}</span>
            <span class="info-value">{{ wsPort }}</span>
          </div>
          <div class="info-yellow-tip" v-html="t('wsPortTip')"></div>
        </div>

        <div class="status-section">
          <div class="status-label">{{ t('pcAddressLabel') }}</div>
          <div class="info-row ip-row">
            <span class="info-label">IP</span>
            <span class="info-value ip-value">{{ ip }}</span>
          </div>
          <div class="info-row">
            <span class="info-label">{{ t('dataPanelLabel') }}</span>
            <span class="info-value ip-value">{{ accessUrl }}</span>
          </div>
          <div class="info-tip" v-if="brokerRunning">
            <a :href="accessUrl" target="_blank" class="quick-link">{{ t('openDataPanel') }}</a>
          </div>
          <div class="info-tip" v-else>
            {{ t('openDataPanelTip') }}
          </div>
        </div>

        <div class="status-section" v-if="apInfo && isOffline">
          <div class="status-label">{{ t('wifiInfoLabel') }}</div>
          <div class="ap-info-banner">
            <div class="ap-warning">
              {{ isOffline ? t('apCreatedOffline') : t('apCreated') }}
            </div>
            <div class="ap-info-row">
              <span class="ap-info-label">{{ t('wifiNameLabel') }}</span>
              <span class="ap-info-value ap-ssid">{{ isOffline ? apInfo.ssid : currentWifiSSID }}</span>
            </div>
            <div class="ap-info-row" v-if="isOffline">
              <span class="ap-info-label">{{ t('wifiPasswordLabel') }}</span>
              <span class="ap-info-value ap-password">{{ apInfo.password }}</span>
            </div>
            <div class="ap-info-row" v-if="isOffline">
              <span class="ap-info-label">{{ t('wifiChannelLabel') }}</span>
              <span class="ap-info-value">{{ apInfo.channel }}</span>
            </div>
            <div v-if="!hotspotStarted && isOffline" class="ap-info-note">
              <div class="ap-fail-tip">
                <br><strong>{{ t('apFailTip') }}</strong>
              </div>
            </div>
          </div>
        </div>

        <div class="status-section">
          <div class="status-label">{{ t('connectedDevicesLabel') }}</div>
          <div class="info-row">
            <span class="info-label">{{ t('deviceCountLabel') }}</span>
            <span class="info-value">{{ t('deviceCountValue', { count: clientCount }) }}</span>
          </div>
        </div>

        <div class="status-section">
          <div class="status-label">{{ t('deviceInfoLabel') }}</div>
          <div class="info-row">
            <span class="info-label">{{ t('serverAddress') }}</span>
            <span class="info-value ip-value">{{ esp32IP }}</span>
          </div>
          <div class="info-row">
            <span class="info-label">{{ t('tcpPortLabel') }}</span>
            <span class="info-value ip-value">{{ tcpPort }}</span>
          </div>
          <div class="info-row">
            <span class="info-label">{{ t('defaultAccountLabel') }}</span>
            <span class="info-value">siot</span>
          </div>
          <div class="info-row">
            <span class="info-label">{{ t('defaultPasswordLabel') }}</span>
            <span class="info-value">dfrobot</span>
          </div>
          <div class="info-note" v-html="t('intranetDeviceTip', { br: '<br>' })"></div>
        </div>
      </div>

      <div class="modal-footer">
        <button class="btn btn-secondary" @click="handleClose">{{ t('close') }}</button>
        <button
          class="btn btn-toggle"
          :class="brokerRunning ? 'btn-danger' : 'btn-success'"
          :disabled="loading"
          @click="toggleBroker"
        >
          {{ loading ? t('processing') : (brokerRunning ? t('stopBroker') : t('startBroker')) }}
        </button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.4);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 10000;
  transition: opacity 0.2s ease;
}

.modal-overlay.closing {
  opacity: 0;
}

.modal-content {
  background: #fff;
  border-radius: 12px;
  width: 560px;
  max-height: 85vh;
  overflow-y: auto;
  box-shadow: 0 8px 30px rgba(0, 0, 0, 0.2);
  scrollbar-width: none;
  -ms-overflow-style: none;
}

.modal-content::-webkit-scrollbar {
  display: none;
}

.modal-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px 20px;
  border-bottom: 1px solid #eee;
}

.modal-header h2 {
  font-size: 16px;
  font-weight: 600;
  color: #333;
  margin: 0;
}

.close-btn {
  background: none;
  border: none;
  font-size: 22px;
  color: #999;
  cursor: pointer;
  padding: 0;
  line-height: 1;
}

.close-btn:hover { color: #333; }

.modal-body { padding: 20px; }

.error-msg {
  background: #fff3cd;
  color: #856404;
  padding: 10px 14px;
  border-radius: 6px;
  font-size: 13px;
  margin-bottom: 16px;
}

.status-section {
  margin-bottom: 16px;
  padding: 14px;
  background: #f8f9fa;
  border-radius: 8px;
}

.status-section:last-child { margin-bottom: 0; }

.status-label {
  font-size: 12px;
  color: #888;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.5px;
  margin-bottom: 10px;
}

.status-row {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 14px;
  color: #333;
}

.status-dot {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  background: #ccc;
  transition: background 0.3s;
}

.status-dot.active {
  background: #00c853;
  box-shadow: 0 0 6px rgba(0, 200, 83, 0.4);
}

.info-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-top: 8px;
  padding: 6px 0;
}

.info-label { font-size: 13px; color: #666; }

.info-value { font-size: 13px; color: #333; font-weight: 500; }

.ip-row { border-bottom: 1px dashed #e0e0e0; padding-bottom: 10px; }

.ip-value {
  font-family: 'Consolas', 'Monaco', monospace;
  font-size: 13px;
  color: #5c9ce6;
  font-weight: 700;
}

.info-tip {
  margin-top: 8px;
  font-size: 12px;
  color: #999;
  padding: 6px 10px;
  background: #e8f0fe;
  border-radius: 4px;
}

.info-note {
  margin-top: 10px;
  font-size: 12px;
  color: #1a73e8;
  padding: 10px 12px;
  background: #e8f0fe;
  border-radius: 6px;
  line-height: 1.6;
  border-left: 3px solid #1a73e8;
}

.info-tip {
  margin-bottom: 12px;
  font-size: 13px;
  color: #cf1322;
  font-weight: 600;
  padding: 8px 12px;
  background: #fff2f0;
  border: 1px solid #ffccc7;
  border-radius: 6px;
  text-align: center;
}

.info-tip .highlight {
  color: #1a73e8;
  font-weight: 700;
}

.info-yellow-tip {
  margin-top: 8px;
  font-size: 12px;
  color: #ad6800;
  padding: 8px 12px;
  background: #fffbe6;
  border: 1px solid #ffe58f;
  border-radius: 6px;
  line-height: 1.5;
}

.quick-link {
  color: #1a73e8;
  text-decoration: none;
  font-weight: 600;
  font-size: 13px;
  display: inline-flex;
  align-items: center;
  gap: 4px;
}

.quick-link:hover {
  text-decoration: underline;
  color: #1557b0;
}

.modal-footer {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  padding: 16px 20px;
  border-top: 1px solid #eee;
}

.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 9px 18px;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-size: 13px;
  line-height: 1.2;
  font-weight: 500;
  transition: all 0.2s, transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.btn:disabled { opacity: 0.6; cursor: not-allowed; }

.btn:hover:not(:disabled) { opacity: 0.88; }

.btn:active:not(:disabled) { transform: scale(0.93); }

.btn-secondary {
  background: #f0f0f0;
  color: #666;
}

.btn-success { background-color: #66bb6a; color: #fff; }

.btn-danger { background-color: #ef5350; color: #fff; }

.btn-toggle { min-width: 90px; }

.ap-info-banner {
  margin-top: 8px;
  padding: 12px;
  background: #e6f7ff;
  border: 1px solid #91d5ff;
  border-radius: 8px;
}

.ap-warning {
  font-size: 13px;
  color: #fa8c16;
  font-weight: 600;
  margin-bottom: 10px;
  padding: 6px 10px;
  background: #fff7e6;
  border-radius: 4px;
  text-align: center;
}

.ap-info-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-top: 6px;
  padding: 4px 0;
}

.ap-info-label {
  font-size: 13px;
  color: #666;
}

.ap-info-value {
  font-size: 13px;
  font-weight: 700;
  font-family: 'Consolas', 'Monaco', monospace;
}

.ap-ssid {
  color: #1890ff;
  font-size: 15px;
}

.ap-password {
  color: #52c41a;
  font-size: 15px;
  letter-spacing: 1px;
}

.ap-info-note {
  margin-top: 8px;
  font-size: 12px;
  color: #595959;
  padding: 6px 10px;
  background: #fafafa;
  border-radius: 4px;
  line-height: 1.5;
}

.ap-fail-tip {
  color: #cf1322;
}
</style>
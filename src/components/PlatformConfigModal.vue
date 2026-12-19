/**
 * 平台连接配置弹窗
 * 配置 SIoT V2 或巴法云 MQTT 的连接参数（服务器地址、端口、用户名、密码等）
 */
<script setup lang="ts">
import { ref, watch, computed } from 'vue'
import type { PlatformConfig, SiotConfig, BafayunConfig } from '@/types'
import { t } from '@/i18n'

const props = defineProps<{
  config: PlatformConfig | null
}>()

const emit = defineEmits<{
  confirm: [config: PlatformConfig]
  cancel: []
}>()

const platform = ref<'siot' | 'bafayun'>('siot')

const siotConfig = ref<SiotConfig>({
  server: '127.0.0.1',
  port: 1883,
  username: 'siot',
  password: 'dfrobot'
})

const bafayunConfig = ref<BafayunConfig>({
  server: 'bemfa.com',
  port: 9504,
  privateKey: ''
})

const isInternalNetwork = computed(() => siotConfig.value.port === 1853)

watch(() => props.config, (newConfig) => {
  if (newConfig) {
    platform.value = newConfig.platform
    
    siotConfig.value = {
      server: newConfig.siot?.server || '127.0.0.1',
      port: newConfig.siot?.port || 1883,
      username: newConfig.siot?.username || 'siot',
      password: newConfig.siot?.password || 'dfrobot'
    }
    
    bafayunConfig.value = {
      server: newConfig.bafayun?.server || 'bemfa.com',
      port: newConfig.bafayun?.port || 9504,
      privateKey: newConfig.bafayun?.privateKey || ''
    }
  }
}, { immediate: true })

watch(() => siotConfig.value.port, (newPort, oldPort) => {
  const wasInternal = oldPort === 1853
  const isInternal = newPort === 1853
  // 只有离开内网模式时才重置地址，进入内网模式时保留现有IP
  if (wasInternal && !isInternal) {
    siotConfig.value.server = '127.0.0.1'
  }
})

const isClosing = ref(false)

const handleClose = () => {
  isClosing.value = true
  setTimeout(() => {
    emit('cancel')
  }, 200)
}

const handleConfirm = () => {
  if (platform.value === 'siot') {
    if (!siotConfig.value.server.trim()) {
      alert(t('alertServerRequired'))
      return
    }
  } else {
    if (!bafayunConfig.value.server.trim()) {
      alert(t('alertServerRequired'))
      return
    }
    if (!bafayunConfig.value.privateKey.trim()) {
      alert(t('alertPrivateKeyRequired'))
      return
    }
  }
  
  const config: PlatformConfig = {
    platform: platform.value,
    siot: { ...siotConfig.value },
    bafayun: { ...bafayunConfig.value }
  }
  isClosing.value = true
  setTimeout(() => {
    emit('confirm', config)
  }, 200)
}
</script>

<template>
  <div class="modal-overlay" :class="{ closing: isClosing }" @click.self="handleClose">
    <div class="modal-content">
      <div class="modal-header">
        <h2>{{ t('platformConfigTitle') }}</h2>
      </div>
      
      <div class="modal-body">
        <div class="platform-options">
          <label>
            <input
              type="radio"
              name="platform"
              value="siot"
              v-model="platform"
            />
            IOT/SIoT V2
          </label>
          <label>
            <input
              type="radio"
              name="platform"
              value="bafayun"
              v-model="platform"
            />
            {{ t('bafayunPlatform') }}
          </label>
        </div>
        
        <div class="config-body">
        <Transition name="content-blur" mode="out-in">
        <div key="siot" v-if="platform === 'siot'">
          <div class="config-item">
            <label>{{ t('serverAddress') }}</label>
            <input v-model="siotConfig.server" type="text" :placeholder="t('serverAddressPlaceholder')" />
          </div>
          
          <div class="config-item">
            <label>{{ t('port') }}</label>
            <div class="port-warning" v-if="isInternalNetwork" v-html="t('internalPortWarning')"></div>
            <div class="port-warning" v-if="!isInternalNetwork" v-html="t('siotPortHint')"></div>
            <input v-model.number="siotConfig.port" type="number" />
          </div>
          
          <template v-if="!isInternalNetwork">
            <div class="config-item">
              <label>{{ t('username') }}</label>
              <input v-model="siotConfig.username" type="text" :placeholder="t('usernamePlaceholder')" />
            </div>
            
            <div class="config-item">
              <label>{{ t('password') }}</label>
              <input v-model="siotConfig.password" type="password" :placeholder="t('passwordPlaceholder')" />
            </div>
          </template>
        </div>
        
        <div key="bafayun" v-else>
          <div class="config-item">
            <label>{{ t('serverAddress') }}</label>
            <input v-model="bafayunConfig.server" type="text" :placeholder="t('serverAddressPlaceholder')" />
          </div>
          
          <div class="config-item">
            <label>{{ t('port') }}</label>
            <input v-model.number="bafayunConfig.port" type="number" />
          </div>
          
          <div class="config-item">
            <label>{{ t('privateKeyLabel') }}</label>
            <input v-model="bafayunConfig.privateKey" type="text" :placeholder="t('privateKeyPlaceholder')" />
          </div>
          
          <div class="hint-panel">
            {{ t('bafayunHint') }}
          </div>
          
          <div class="info-panel">
            <h4>{{ t('bafayunInfoTitle') }}</h4>
            <p v-html="t('bafayunInfoContent')"></p>
          </div>
        </div>
        </Transition>
        </div>
      </div>
      
      <div class="modal-footer">
        <button class="btn btn-secondary" @click="handleClose">{{ t('cancel') }}</button>
        <button class="btn btn-success" @click="handleConfirm">{{ t('done') }}</button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.platform-options {
  display: flex;
  gap: 20px;
  margin-bottom: 20px;
}

.platform-options label {
  display: flex;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  font-size: 14px;
  color: #444;
}

.platform-options input[type="radio"] {
  width: 16px;
  height: 16px;
  cursor: pointer;
}

.config-item {
  margin-bottom: 16px;
}

.config-item label {
  display: block;
  margin-bottom: 6px;
  font-size: 13px;
  color: #555;
  font-weight: 500;
}

.config-item input {
  width: 100%;
  padding: 8px 12px;
  border: 1px solid #ddd;
  border-radius: 6px;
  font-size: 13px;
  transition: border-color 0.2s;
}

.config-item input:focus {
  outline: none;
  border-color: #5c9ce6;
}

.port-warning {
  background: #fff3cd;
  border: 1px solid #ffc107;
  color: #856404;
  padding: 6px 10px;
  border-radius: 4px;
  font-size: 12px;
  margin-bottom: 6px;
}

.info-panel {
  background: #f5f5f5;
  border-radius: 6px;
  padding: 12px;
  margin-top: 16px;
}

.hint-panel {
  background: #e3f2fd;
  border: 1px solid #90caf9;
  border-radius: 6px;
  padding: 10px 12px;
  margin-top: 12px;
  font-size: 12px;
  color: #1565c0;
  line-height: 1.5;
}

.info-panel h4 {
  font-size: 13px;
  margin-bottom: 8px;
  color: #333;
  font-weight: 600;
}

.info-panel p {
  font-size: 12px;
  color: #666;
  line-height: 1.6;
}

.modal-footer {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  padding-top: 16px;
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

.btn:hover {
  opacity: 0.88;
}

.btn:active {
  transform: scale(0.93);
}

.btn-success {
  background-color: #66bb6a;
  color: #fff;
}

.btn-secondary {
  background-color: #e8e8e8;
  color: #444;
}

.config-body {
  height: 175px;
  overflow-y: auto;
}

:deep(.modal-content) {
  min-width: 384px !important;
  max-width: 384px !important;
  width: 384px !important;
}

.config-body::-webkit-scrollbar {
  width: 5px;
}

.config-body::-webkit-scrollbar-track {
  background: transparent;
}

.config-body::-webkit-scrollbar-thumb {
  background: #c0c0c0;
  border-radius: 3px;
}

.config-body::-webkit-scrollbar-thumb:hover {
  background: #a0a0a0;
}

.content-blur-enter-active {
  transition: opacity 0.2s ease, filter 0.2s ease;
}
.content-blur-leave-active {
  transition: opacity 0.15s ease, filter 0.15s ease;
}
.content-blur-enter-from {
  opacity: 0;
  filter: blur(6px);
}
.content-blur-leave-to {
  opacity: 0;
  filter: blur(6px);
}
</style>
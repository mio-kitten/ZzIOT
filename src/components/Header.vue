/**
 * 顶部标题栏组件
 * 显示应用标题、连接状态、项目选择器、全屏/项目管理按钮
 */
<script setup lang="ts">
import { ref, computed } from 'vue'
import { t, currentLang, toggleLang } from '../i18n'

const props = defineProps<{
  isConnected: boolean
  projectId: string
  showFullscreenBtn: boolean
  showProjectSelector: boolean
  projects: any[]
  isEditorMode: boolean
  showProjectManagerBtn: boolean
  switchCooldown: boolean
  hideContent?: boolean
  isImporting?: boolean
}>()

const emit = defineEmits<{
  connect: []
  disconnect: []
  openProjectManager: []
  toggleFullscreen: []
  selectProject: [id: string]
  scrollToCenter: []
  createProject: []
  openIoTService: []
  exportProjects: []
  importProjects: [files: FileList]
  checkUpdate: []
  importStart: []
  importCancel: []
}>()

const fileInputRef = ref<HTMLInputElement | null>(null)
let importFileSelected = false

const handleExport = () => {
  emit('exportProjects')
}

const handleImportClick = () => {
  importFileSelected = false
  emit('importStart')
  const onFocus = () => {
    window.removeEventListener('focus', onFocus)
    setTimeout(() => {
      if (!importFileSelected) {
        emit('importCancel')
      }
    }, 100)
  }
  window.addEventListener('focus', onFocus)
  fileInputRef.value?.click()
}

const handleFileChange = (e: Event) => {
  importFileSelected = true
  const input = e.target as HTMLInputElement
  const files = input.files
  if (files && files.length > 0) {
    emit('importProjects', files)
  }
  input.value = ''
}



const handleChangeProject = (e: Event) => {
  const projectId = (e.target as HTMLSelectElement).value
  if (projectId) {
    emit('selectProject', projectId)
  }
}

const headerTitle = computed(() => {
  if (!props.projectId || !props.showProjectSelector) {
    return t('projectManager')
  }
  return props.isEditorMode ? t('editMode') : t('viewMode')
})
</script>

<template>
  <header class="blue-header">
    <template v-if="!hideContent">
      <div class="header-left">
        <Transition name="title-switch" mode="out-in" appear>
          <div v-if="showProjectManagerBtn" key="editor" style="display: flex; align-items: center;">
            <button class="btn btn-secondary" @click="emit('openProjectManager')" style="margin-right: 12px;">
              {{ t('projectManager') }}
            </button>
            <select :value="projectId" class="project-select" :disabled="switchCooldown" @change="handleChangeProject" style="background: rgba(255,255,255,0.2); color: white; border: none; padding: 6px 12px; border-radius: 4px; font-size: 13px;">
              <option v-if="projects.length === 0" value="">{{ t('noProjectSelected') }}</option>
              <option v-for="project in projects" :key="project.id" :value="project.id">{{ project.name }}</option>
            </select>
            <button class="btn btn-secondary" @click="emit('openIoTService')" style="margin-left: 12px;">
              {{ t('intranetService') }}
            </button>
          </div>
          <div v-else key="pm" style="display: flex; align-items: center;">
            <button class="btn btn-secondary" @click="emit('createProject')" style="margin-right: 12px;">
              {{ t('newProject') }}
            </button>
            <button class="btn btn-secondary" @click="handleExport" style="margin-right: 12px;" :title="t('exportTitle')">
              {{ t('export') }}
            </button>
            <button class="btn btn-secondary btn-import" @click="handleImportClick" :disabled="isImporting" style="margin-right: 12px;" :title="isImporting ? t('importTitleBusy') : t('importTitle')">
              <span v-if="isImporting" class="import-spinner"></span>
              <span :style="{ visibility: isImporting ? 'hidden' : 'visible' }">{{ t('import') }}</span>
            </button>
            <input
              ref="fileInputRef"
              type="file"
              accept=".zpds,.zipd"
              multiple
              style="display: none"
              @change="handleFileChange"
            />
            <button class="btn btn-secondary" @click="emit('openIoTService')" style="margin-right: 12px;">
              {{ t('intranetService') }}
            </button>
          </div>
        </Transition>
      </div>
      
      <Transition name="title-switch" mode="out-in" appear>
        <h1 :key="headerTitle">{{ headerTitle }}</h1>
      </Transition>
      
      <div class="header-right">
        <Transition name="title-switch" mode="out-in" appear>
          <div v-if="showProjectSelector" key="editor" style="display: flex; align-items: center;">
            <div class="connection-status">
              <span class="status-dot" :class="{ connected: isConnected, disconnected: !isConnected }"></span>
            </div>
            
            <button
              class="btn"
              :class="isConnected ? 'btn-danger' : 'btn-success'"
              @click="isConnected ? emit('disconnect') : emit('connect')"
              style="margin-left: 8px;"
            >
              {{ isConnected ? t('disconnect') : t('connect') }}
            </button>
            
            <button v-if="!isEditorMode" class="btn btn-secondary" style="margin-left: 12px;" @click="emit('checkUpdate')" :title="t('checkUpdateTitle')">
              {{ t('checkUpdate') }}
            </button>
            
            <button
              class="btn btn-secondary"
              style="margin-left: 12px;"
              @click="emit('scrollToCenter')"
            >
              {{ t('backToCenter') }}
            </button>
            
            <button 
              v-if="showFullscreenBtn"
              class="btn btn-secondary" 
              style="margin-left: 12px;"
              @click="emit('toggleFullscreen')"
            >
              {{ t('fullscreen') }}
            </button>
          </div>
          <div v-else key="pm" style="display: flex; align-items: center;">
            <div class="connection-status">
              <span class="status-dot" :class="{ connected: isConnected, disconnected: !isConnected }"></span>
            </div>
            
            <button
              class="btn"
              :class="isConnected ? 'btn-danger' : 'btn-success'"
              @click="isConnected ? emit('disconnect') : emit('connect')"
              style="margin-left: 8px;"
            >
              {{ isConnected ? t('disconnect') : t('connect') }}
            </button>

            <button
              v-if="!isEditorMode"
              type="button"
              class="lang-toggle-btn"
              :title="currentLang === 'zh' ? 'English' : '中文'"
              @click="toggleLang"
            >
              {{ currentLang === 'zh' ? '中' : 'EN' }}
            </button>
            
            <button v-if="!isEditorMode" class="btn btn-secondary" style="margin-left: 12px;" @click="emit('checkUpdate')" :title="t('checkUpdateTitle')">
              {{ t('checkUpdate') }}
            </button>
          </div>
        </Transition>
      </div>
    </template>
  </header>
</template>

<style scoped>
.header-left {
  display: flex;
  align-items: center;
  position: relative;
  z-index: 1;
}

.header-right {
  display: flex;
  align-items: center;
  position: relative;
  z-index: 1;
}

.blue-header h1 {
  position: absolute;
  left: 50%;
  transform: translateX(-50%);
  margin: 0;
}

/* 标题切换动画：先隐藏再虚化淡入，共 0.5s */
.title-switch-enter-active {
  transition: opacity 0.35s ease, filter 0.35s ease;
}
.title-switch-leave-active {
  transition: opacity 0.15s ease;
}
.title-switch-enter-from {
  opacity: 0;
  filter: blur(6px);
}
.title-switch-leave-to {
  opacity: 0;
}

.project-select {
  transition: box-shadow 0.2s;
}

.project-select option {
  color: #333;
}

.project-select:disabled {
  opacity: 0.5;
  cursor: not-allowed;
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
  transition: all 0.2s, transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
  font-weight: 500;
}

.btn:hover {
  opacity: 0.88;
}

.btn:active {
  transform: scale(0.93);
}

.connection-status {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 8px 14px;
  font-size: 14px;
  color: #333;
}

.status-dot {
  width: 12px;
  height: 12px;
  border-radius: 50%;
  flex-shrink: 0;
  margin-top: 1px;
}

.status-dot.connected {
  background: #00e676;
  box-shadow: 0 0 8px rgba(0, 230, 118, 0.6);
}

.status-dot.disconnected {
  background: #ff5252;
  box-shadow: 0 0 8px rgba(255, 82, 82, 0.6);
}

.status-text {
  line-height: 1;
}

.status-text.connected {
  color: #00e676;
}

.status-text.disconnected {
  color: #ff5252;
}

.btn-success {
  background-color: #66bb6a;
  color: #fff;
}

.btn-danger {
  background-color: #ef5350;
  color: #fff;
}

.header-right .btn-success:hover {
  background-color: #81c784;
  box-shadow: 0 0 8px rgba(255, 255, 255, 0.8);
  opacity: 1;
}

.header-right .btn-danger:hover {
  background-color: #e57373;
  box-shadow: 0 0 8px rgba(255, 255, 255, 0.8);
  opacity: 1;
}

.btn-secondary {
  background-color: rgba(255, 255, 255, 0.25);
  color: #fff;
}

.header-left .btn-secondary:hover,
.header-right .btn-secondary:hover {
  background-color: rgba(255, 255, 255, 0.45);
  box-shadow: 0 0 8px rgba(255, 255, 255, 0.8);
  opacity: 1;
}

.project-select:hover {
  box-shadow: 0 0 8px rgba(255, 255, 255, 0.8);
}

.import-spinner {
  position: absolute;
  top: 50%;
  left: 50%;
  width: 16px;
  height: 16px;
  margin-top: -8px;
  margin-left: -8px;
  border: 2px solid rgba(255, 255, 255, 0.3);
  border-top-color: #fff;
  border-radius: 50%;
  animation: import-spin 0.6s linear infinite;
}

.btn-import {
  position: relative;
}

/* 中英文切换圆圈按钮 */
.lang-toggle-btn {
  width: 32px;
  height: 32px;
  margin-left: 12px;
  border: none;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.25);
  color: #fff;
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  transition: background 0.2s, box-shadow 0.2s, transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.lang-toggle-btn:hover {
  background-color: rgba(255, 255, 255, 0.45);
  box-shadow: 0 0 8px rgba(255, 255, 255, 0.8);
}

.lang-toggle-btn:active {
  transform: scale(0.93);
}

@keyframes import-spin {
  to { transform: rotate(360deg); }
}
</style>
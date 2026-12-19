/**
 * 命令窗口警告弹窗
 * 提醒用户不要关闭后台运行的服务命令窗口，避免面板功能异常
 */
<script setup lang="ts">
import { ref } from 'vue'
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
</script>

<template>
  <div class="cmd-warning-overlay" :class="{ closing: isClosing }" @click.self="handleClose">
    <div class="cmd-warning-modal">
      <div class="warning-icon">⚠️</div>
      <div class="warning-title">{{ t('cmdWarningTitle') }}</div>
      <div class="warning-body">
        <p v-html="t('cmdWarningBody1', { strong1: '<strong>' + t('cmdWarningCoreService') + '</strong>' })"></p>
        <p v-html="t('cmdWarningBody2', { strong1: '<strong>' + t('cmdWarningUnusable') + '</strong>' })"></p>
        <p v-html="t('cmdWarningBody3', { strong1: '<strong>' + t('cmdWarningManualMode') + '</strong>', strong2: '<strong>' + t('cmdWarningRefresh') + '</strong>' })"></p>
        <p v-html="t('cmdWarningBody4', { strong1: '<strong>' + t('cmdWarningNoRefresh') + '</strong>' })"></p>
      </div>
      <div class="warning-footer">
        <button class="warning-btn" @click="handleClose">{{ t('gotIt') }}</button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.cmd-warning-overlay {
  position: fixed;
  top: 0;
  left: 0;
  width: 100vw;
  height: 100vh;
  background: rgba(0, 0, 0, 0.45);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 99999;
  animation: cmdFadeIn 0.3s ease backwards;
}

.cmd-warning-overlay.closing {
  animation: cmdFadeOut 0.2s ease forwards;
}

.cmd-warning-modal {
  background: #fffbe6;
  border: 2px solid #ffe58f;
  border-radius: 12px;
  padding: 32px 36px;
  max-width: 420px;
  width: 90%;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.2);
  text-align: center;
  animation: cmdBounceIn 0.45s ease backwards;
}

.cmd-warning-overlay.closing .cmd-warning-modal {
  animation: cmdSlideOut 0.2s ease forwards;
}

@keyframes cmdFadeIn {
  from { opacity: 0; }
  to { opacity: 1; }
}

@keyframes cmdFadeOut {
  from { opacity: 1; }
  to { opacity: 0; }
}

@keyframes cmdBounceIn {
  0%   { opacity: 0; transform: scale(0.8) translateY(-20px); }
  60%  { opacity: 1; transform: scale(1.04) translateY(2px); }
  80%  { transform: scale(0.97) translateY(-1px); }
  100% { opacity: 1; transform: scale(1) translateY(0); }
}

@keyframes cmdSlideOut {
  from {
    opacity: 1;
    transform: scale(1) translateY(0);
  }
  to {
    opacity: 0;
    transform: scale(0.9) translateY(-20px);
  }
}

.warning-icon {
  font-size: 48px;
  margin-bottom: 12px;
}

.warning-title {
  font-size: 18px;
  font-weight: 700;
  color: #ad6800;
  margin-bottom: 16px;
}

.warning-body {
  font-size: 14px;
  color: #5a4000;
  line-height: 1.7;
  text-align: left;
}

.warning-body p {
  margin: 6px 0;
}

.warning-body strong {
  color: #d4380d;
}

.warning-footer {
  margin-top: 20px;
}

.warning-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  background: #ffa940;
  color: #fff;
  border: none;
  border-radius: 6px;
  padding: 10px 32px;
  font-size: 14px;
  line-height: 1.2;
  cursor: pointer;
  font-weight: 600;
  transition: background 0.2s, transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.warning-btn:hover {
  background: #fa8c16;
}

.warning-btn:active {
  transform: scale(0.93);
}
</style>
/**
 * 左侧组件面板
 * 提供可拖拽的组件列表（基础组件和显示组件），用户可搜索过滤并拖入画布
 */
<script setup lang="ts">
import { ref } from 'vue'
import { t } from '@/i18n'

const searchQuery = ref('')

const basicComponents = [
  { id: 'button', icon: '◉' },
  { id: 'switch', icon: '⚇' },
  { id: 'slider', icon: '▭' },
  { id: 'input', icon: '▭' },
  { id: 'radio', icon: '◎' },
  { id: 'text', icon: 'T' },
  { id: 'textarea', icon: 'TT' },
  { id: 'light', icon: '☀' }
]

const displayComponents = [
  { id: 'lineChart', icon: '〰' },
  { id: 'barChart', icon: '▮' },
  { id: 'miniArea', icon: '∿' }
]

const decorativeComponents = [
  { id: 'decorativeText', icon: 'T' },
  { id: 'image', icon: '▣' }
]

const compName = (id: string) => t(`comp.${id}`)

const handleDragStart = (e: DragEvent, type: string) => {
  if (e.dataTransfer) {
    e.dataTransfer.setData('widgetType', type)
  }
}

const emit = defineEmits<{
  addWidget: [type: string, x: number, y: number]
}>()

const handleDoubleClick = (type: string, e: MouseEvent) => {
  // 传递鼠标 y 坐标（clientY），x 用 -1 作为标志，由父组件计算紧靠侧栏右边缘的位置
  emit('addWidget', type, -1, e.clientY)
}
</script>

<template>
  <aside class="sidebar-left">
    <div class="search-box">
      <input
        v-model="searchQuery"
        type="text"
        :placeholder="t('searchComponents')"
      />
    </div>
    
    <div class="component-group">
      <div class="group-title">{{ t('groupBasic') }}</div>
      <div
        v-for="comp in basicComponents.filter(c => searchQuery === '' || compName(c.id).toLowerCase().includes(searchQuery.toLowerCase()))"
        :key="comp.id"
        class="component-item"
        :draggable="true"
        @dragstart="handleDragStart($event, comp.id)"
        @dblclick="handleDoubleClick(comp.id, $event)"
      >
        <span>{{ comp.icon }}</span>
        <span>{{ compName(comp.id) }}</span>
      </div>
    </div>
    
    <div class="component-group">
      <div class="group-title">{{ t('groupDecorative') }}</div>
      <div
        v-for="comp in decorativeComponents.filter(c => searchQuery === '' || compName(c.id).toLowerCase().includes(searchQuery.toLowerCase()))"
        :key="comp.id"
        class="component-item"
        :draggable="true"
        @dragstart="handleDragStart($event, comp.id)"
        @dblclick="handleDoubleClick(comp.id, $event)"
      >
        <span>{{ comp.icon }}</span>
        <span>{{ compName(comp.id) }}</span>
      </div>
    </div>
    
    <div class="component-group">
      <div class="group-title">{{ t('groupDisplay') }}</div>
      <div
        v-for="comp in displayComponents.filter(c => searchQuery === '' || compName(c.id).toLowerCase().includes(searchQuery.toLowerCase()))"
        :key="comp.id"
        class="component-item"
        :draggable="true"
        @dragstart="handleDragStart($event, comp.id)"
        @dblclick="handleDoubleClick(comp.id, $event)"
      >
        <span>{{ comp.icon }}</span>
        <span>{{ compName(comp.id) }}</span>
      </div>
    </div>
  </aside>
</template>
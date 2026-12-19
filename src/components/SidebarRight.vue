 
 
 /**
 * 右侧属性配置面板
 * 选中组件后显示其属性配置项：尺寸、主题、MQTT主题、数据源等
 */
<script setup lang="ts">
import { computed, ref } from 'vue';
import type { Widget, ThemeConfig, DataPoint } from '@/types';
import { getWidgetMinSize } from '@/utils/widgetMinSize';
import { t } from '@/i18n';

const props = defineProps<{
  widget: Widget | undefined;
  widgetData: Record<string, DataPoint[]> | undefined;
}>();

const emit = defineEmits<{
  update: [
    updates: Record<string, unknown>
  ];
  remove: [
  ];
  clearData: [
  ];
  sendMessage: [
    topic: string, message: string
  ];
}>();
const inputValue = (event: Event) => {
  const target = event.target as HTMLInputElement | HTMLSelectElement | null
  return target?.value ?? ''
}

const getTopic = (config: unknown) => {
  if (typeof config === 'object' && config !== null && 'topic' in config) {
    return String((config as Record<string, unknown>).topic ?? '')
  }
  return ''
}

const handleUpdateDisplayMode = (value: string) => {
  emit('update', { displayMode: value as 'multiTopic' | 'singleTopic' })
}

const handleUpdateTextareaDisplayMode = (value: string) => {
  emit('update', { displayMode: value as 'multiTopic' | 'singleTopic' })
}

const colors = [
  '#5c9ce6', '#66bb6a', '#ffa726', '#ef5350',
  '#9c27b0', '#00bcd4', '#ffeb3b', '#e91e63'
];

const lineChartConfig = computed(() => {
  if (!props.widget || props.widget.type !== 'lineChart')
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    maxDataPoints: number;
    yAxisUnit: string;
    displayMode: 'multiTopic' | 'singleTopic';
    topic?: string;
    themes: ThemeConfig[];
  };
});

const inputConfig = computed(() => {
  if (!props.widget || props.widget.type !== 'input')
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    topic: string;
    placeholder: string;
  };
});

const buttonConfig = computed(() => {
  if (!props.widget || props.widget.type !== 'button')
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    buttonText: string;
    sendContent: string;
    topic: string;
    displayMode: 'button' | 'image';
    imageData: string | null;
    imageId: string | null;
    imageName: string;
  };
});

const switchConfig = computed(() => {
  if (!props.widget || props.widget.type !== 'switch')
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    onDisplay: string;
    offDisplay: string;
    onSend: string;
    offSend: string;
  };
});

const sliderConfig = computed(() => {
  if (!props.widget || props.widget.type !== 'slider')
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    minValue: number;
    maxValue: number;
    step: number;
  };
});

const textConfig = computed(() => {
  if (!props.widget || (props.widget.type !== 'text' && props.widget.type !== 'textarea'))
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    textColor: string;
    topic?: string;
    displayMode?: 'multiTopic' | 'singleTopic';
    themes?: ThemeConfig[];
  };
});

const handleUpdateTitle = (value: string) => {
  emit('update', { title: value });
};

const CANVAS_SIZE = 3000

const handleUpdateWidth = (value: number) => {
  const min = props.widget ? getWidgetMinSize(props.widget.type).width : 100
  const cfg = props.widget?.config as Record<string, unknown> | undefined
  const x = (cfg?.x as number) ?? 0
  const max = CANVAS_SIZE - x
  const val = Math.max(min, Math.min(value, max))
  if (props.widget?.type === 'light') {
    const y = (cfg?.y as number) ?? 0
    const maxH = CANVAS_SIZE - y
    emit('update', { width: val, height: Math.max(min, Math.min(val, maxH)) })
  } else {
    emit('update', { width: val })
  }
};

const handleUpdateHeight = (value: number) => {
  const min = props.widget ? getWidgetMinSize(props.widget.type).height : 60
  const cfg = props.widget?.config as Record<string, unknown> | undefined
  const y = (cfg?.y as number) ?? 0
  const max = CANVAS_SIZE - y
  const val = Math.max(min, Math.min(value, max))
  if (props.widget?.type === 'light') {
    const x = (cfg?.x as number) ?? 0
    const maxW = CANVAS_SIZE - x
    emit('update', { width: Math.max(min, Math.min(val, maxW)), height: val })
  } else {
    emit('update', { height: val })
  }
};

const handleUpdateMaxDataPoints = (value: number) => {
  emit('update', { maxDataPoints: value });
};

const handleUpdateYAxisUnit = (value: string) => {
  emit('update', { yAxisUnit: value });
};

const handleUpdateTheme = (index: number, updates: Partial<ThemeConfig>) => {
  if (props.widget?.type === 'lineChart' && lineChartConfig.value) {
    const themes = [...lineChartConfig.value.themes];
    themes[index] = { ...themes[index], ...updates };
    emit('update', { themes });
  } else if (props.widget?.type === 'textarea' && textConfig.value?.themes) {
    const themes = [...textConfig.value.themes];
    themes[index] = { ...themes[index], ...updates };
    emit('update', { themes });
  }
};

const handleAddTheme = () => {
  if (props.widget?.type === 'lineChart' && lineChartConfig.value) {
    const themeCount = lineChartConfig.value.themes.length
    const availableColor = colors[themeCount % colors.length]
    const newTheme: ThemeConfig = {
      id: `theme-${Date.now()}`,
      name: t('lineNameDefault', { n: themeCount + 1 }),
      topic: '',
      color: availableColor
    };
    const themes = [...lineChartConfig.value.themes, newTheme];
    emit('update', { themes });
  } else if (props.widget?.type === 'textarea' && textConfig.value?.themes) {
    const themeCount = textConfig.value.themes.length
    const availableColor = colors[themeCount % colors.length]
    const newTheme: ThemeConfig = {
      id: `theme-${Date.now()}`,
      name: t('themeDefault', { n: themeCount + 1 }),
      topic: '',
      color: availableColor
    };
    const themes = [...textConfig.value.themes, newTheme];
    emit('update', { themes });
  }
};

const handleRemoveTheme = (index: number) => {
  if (props.widget?.type === 'lineChart' && lineChartConfig.value) {
    if (lineChartConfig.value.themes.length <= 1) return;
    const themes = lineChartConfig.value.themes.filter((_, i) => i !== index);
    emit('update', { themes });
  } else if (props.widget?.type === 'textarea' && textConfig.value?.themes) {
    if (textConfig.value.themes.length <= 1) return;
    const themes = textConfig.value.themes.filter((_, i) => i !== index);
    emit('update', { themes });
  }
};

const handleUpdateButtonText = (value: string) => {
  emit('update', { buttonText: value });
};

const handleUpdateSendContent = (value: string) => {
  emit('update', { sendContent: value });
};

const handleUpdateOnDisplay = (value: string) => {
  emit('update', { onDisplay: value });
};

const handleUpdateOffDisplay = (value: string) => {
  emit('update', { offDisplay: value });
};

const handleUpdateOnSend = (value: string) => {
  emit('update', { onSend: value });
};

const handleUpdateOffSend = (value: string) => {
  emit('update', { offSend: value });
};

const handleUpdateMinValue = (value: number) => {
  emit('update', { minValue: value });
};

const handleUpdateMaxValue = (value: number) => {
  emit('update', { maxValue: value });
};

const handleUpdateStep = (value: number) => {
  emit('update', { step: value });
};

const jumpInput = ref('')

const handleJumpValue = () => {
  const val = parseFloat(jumpInput.value)
  if (!isNaN(val)) {
    emit('update', { jumpValue: val })
  }
  jumpInput.value = ''
}

const barChartConfig = computed(() => {
  if (!props.widget || props.widget.type !== 'barChart')
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    maxDataPoints: number;
    yAxisUnit: string;
    topic: string;
    color: string;
    labelText?: string;
  };
});

const miniAreaConfig = computed(() => {
  if (!props.widget || props.widget.type !== 'miniArea')
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    topic: string;
    labelText: string;
    unit: string;
    color: string;
    maxDataPoints: number;
  };
});

const handleUpdateColor = (value: string) => {
  emit('update', { color: value });
};

const handleUpdateTextColor = (value: string) => {
  emit('update', { textColor: value });
};

const handleUpdateLabelText = (value: string) => {
  emit('update', { labelText: value });
};

const handleUpdateUnit = (value: string) => {
  emit('update', { unit: value });
};

const radioConfig = computed(() => {
  if (!props.widget || props.widget.type !== 'radio')
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    topic: string;
    orientation?: 'horizontal' | 'vertical';
    options: { label: string; value: string }[];
  };
});

const decorativeTextConfig = computed(() => {
  if (!props.widget || props.widget.type !== 'decorativeText')
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    content: string;
    textColor: string;
    fontSize: number;
    fontWeight: 'normal' | 'bold';
    hideMode: 'none' | 'title' | 'bg' | 'bgAndTitle';
  };
});

const imageConfig = computed(() => {
  if (!props.widget || props.widget.type !== 'image')
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    imageData: string | null;
    imageId: string | null;
    imageName: string;
  };
});

const handleUpdateContent = (value: string) => {
  emit('update', { content: value });
};

const handleUpdateFontSize = (value: number) => {
  emit('update', { fontSize: value });
};

const handleUpdateFontWeight = (value: 'normal' | 'bold') => {
  emit('update', { fontWeight: value });
};

const handleUpdateHideMode = (value: string) => {
  emit('update', { hideMode: value as 'none' | 'title' | 'bg' | 'bgAndTitle' });
};

const hexToRgb = (hex: string): string => {
  const cleanHex = hex.replace('#', '');
  const r = parseInt(cleanHex.substring(0, 2), 16);
  const g = parseInt(cleanHex.substring(2, 4), 16);
  const b = parseInt(cleanHex.substring(4, 6), 16);
  return `R:${r} G:${g} B:${b}`;
};

const handleUpdateRadioOption = (index: number, field: 'label' | 'value', value: string) => {
  const options = [...(radioConfig.value?.options || [])];
  options[index] = { ...options[index], [field]: value };
  emit('update', { options });
};

const handleAddRadioOption = () => {
  const options = [...(radioConfig.value?.options || [])];
  options.push({ label: t('optionDefault', { n: options.length + 1 }), value: '' });
  emit('update', { options });
};

const handleRemoveRadioOption = (index: number) => {
  const options = radioConfig.value?.options || [];
  if (options.length <= 1) return;
  const newOptions = options.filter((_, i) => i !== index);
  emit('update', { options: newOptions });
};

const imageFileInput = ref<HTMLInputElement | null>(null)

const handleImageUpload = (event: Event) => {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return

  const allowedTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/svg+xml', 'image/webp']
  const allowedExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.svg', '.webp']

  const isAllowed = allowedTypes.includes(file.type) ||
    (!file.type && allowedExtensions.some(ext => file.name.toLowerCase().endsWith(ext)))

  if (!isAllowed) {
    alert(t('imageFormatError'))
    input.value = ''
    return
  }

  const reader = new FileReader()
  reader.onload = (e) => {
    const imageData = e.target?.result as string
    const imageId = `img_${Date.now()}_${Math.random().toString(36).slice(2, 8)}`
    emit('update', {
      imageData,
      imageId,
      imageName: file.name
    })
  }
  reader.readAsDataURL(file)
}

const handleClearImage = () => {
  emit('update', {
    imageData: null,
    imageId: null,
    imageName: ''
  })
}

const handleUpdateButtonDisplayMode = (value: string) => {
  emit('update', { displayMode: value as 'button' | 'image' })
}

const buttonImageFileInput = ref<HTMLInputElement | null>(null)

const handleButtonImageUpload = (event: Event) => {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return

  const allowedTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/svg+xml', 'image/webp']
  const allowedExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.svg', '.webp']

  const isAllowed = allowedTypes.includes(file.type) ||
    (!file.type && allowedExtensions.some(ext => file.name.toLowerCase().endsWith(ext)))

  if (!isAllowed) {
    alert(t('imageFormatError'))
    input.value = ''
    return
  }

  const reader = new FileReader()
  reader.onload = (e) => {
    const imageData = e.target?.result as string
    const imageId = `img_${Date.now()}_${Math.random().toString(36).slice(2, 8)}`
    emit('update', {
      imageData,
      imageId,
      imageName: file.name
    })
  }
  reader.readAsDataURL(file)
}

const handleButtonClearImage = () => {
  emit('update', {
    imageData: null,
    imageId: null,
    imageName: ''
  })
}

const lightConfig = computed(() => {
  if (!props.widget || props.widget.type !== 'light')
    return null;
  return props.widget.config as {
    title: string;
    width: number;
    height: number;
    topic: string;
    forceOff?: boolean;
    colors: { id: string; matchValue: string; color: string }[];
  };
});

const handleUpdateLightColor = (index: number, updates: Record<string, string>) => {
  if (!lightConfig.value) return;
  const colors = [...lightConfig.value.colors];
  colors[index] = { ...colors[index], ...updates };
  emit('update', { colors });
};

const handleAddLightColor = () => {
  if (!lightConfig.value) return;
  const count = lightConfig.value.colors.length;
  const availableColor = colors[count % colors.length];
  const newColor = {
    id: `lc-${Date.now()}`,
    matchValue: '',
    color: availableColor
  };
  const newColors = [...lightConfig.value.colors, newColor];
  emit('update', { colors: newColors });
};

const handleRemoveLightColor = (index: number) => {
  if (!lightConfig.value) return;
  if (lightConfig.value.colors.length <= 1) return;
  const newColors = lightConfig.value.colors.filter((_, i) => i !== index);
  emit('update', { colors: newColors });
};

const handleToggleForceOff = () => {
  const topic = props.widget?.config?.topic as string | undefined
  if (topic) {
    emit('sendMessage', topic, 'off')
  } else {
    emit('clearData')
  }
};
</script>

<template>
  <aside class="sidebar-right">
    <div class="panel-header">
      <span class="panel-title">{{ t('widgetProps') }}</span>
    </div>
    
    <div v-if="widget" class="panel-content">
      <div class="config-section">

        <div class="config-item">
          <label>{{ t('widgetTitleLabel') }}</label>
          <input
            :value="widget.config.title"
            @input="handleUpdateTitle(inputValue($event))"
            type="text"
            class="config-input"
          />
        </div>
        
        <div v-if="widget.type === 'radio'" class="config-item">
          <label>{{ t('orientation') }}</label>
          <div class="orientation-toggle">
            <button
              class="orientation-btn"
              :class="{ active: radioConfig?.orientation !== 'vertical' }"
              @click="emit('update', { orientation: 'horizontal' })"
            >
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <rect x="3" y="6" width="18" height="12" rx="2"/>
                <line x1="8" y1="10" x2="8" y2="14"/>
                <line x1="16" y1="10" x2="16" y2="14"/>
              </svg>
              {{ t('horizontal') }}
            </button>
            <button
              class="orientation-btn"
              :class="{ active: radioConfig?.orientation === 'vertical' }"
              @click="emit('update', { orientation: 'vertical' })"
            >
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <rect x="6" y="3" width="12" height="18" rx="2"/>
                <line x1="10" y1="8" x2="14" y2="8"/>
                <line x1="10" y1="16" x2="14" y2="16"/>
              </svg>
              {{ t('vertical') }}
            </button>
          </div>
        </div>
        
        <div v-if="widget.type !== 'lineChart' && widget.type !== 'textarea' && widget.type !== 'decorativeText' && widget.type !== 'image' && widget.type !== 'button' && widget.type !== 'switch'" class="config-item">
          <label>Topic</label>
          <input
            :value="getTopic(widget.config)"
            @input="emit('update', { topic: inputValue($event) })"
            type="text"
            class="config-input"
            :placeholder="t('topicPlaceholder')"
          />
        </div>
        <div v-if="widget.type === 'lineChart' && lineChartConfig?.displayMode === 'singleTopic'" class="config-item">
          <label>Topic</label>
          <input
            :value="getTopic(widget.config)"
            @input="emit('update', { topic: inputValue($event) })"
            type="text"
            class="config-input"
            :placeholder="t('topicPlaceholder')"
          />
        </div>
        <div v-if="widget.type === 'textarea' && textConfig?.displayMode === 'singleTopic'" class="config-item">
          <label>Topic</label>
          <input
            :value="textConfig?.topic"
            @input="emit('update', { topic: inputValue($event) })"
            type="text"
            class="config-input"
            :placeholder="t('topicPlaceholder')"
          />
        </div>
        
        <div class="config-item checkbox-item" v-if="widget.type !== 'decorativeText' && widget.type !== 'light'">
          <label>{{ t('hideBg') }}</label>
          <input 
            type="checkbox" 
            class="checkbox" 
            :checked="(widget.config as Record<string, unknown>).transparent === true"
            @change="emit('update', { transparent: ($event.target as HTMLInputElement).checked })"
          />
        </div>

        <div v-if="widget.type === 'decorativeText'" class="config-item">
          <label>{{ t('hideOptions') }}</label>
          <div class="hide-mode-toggle">
            <button
              class="hide-mode-btn"
              :class="{ active: decorativeTextConfig?.hideMode === 'none' || !decorativeTextConfig?.hideMode }"
              @click="handleUpdateHideMode('none')"
            >
              {{ t('hideNone') }}
            </button>
            <button
              class="hide-mode-btn"
              :class="{ active: decorativeTextConfig?.hideMode === 'title' }"
              @click="handleUpdateHideMode('title')"
            >
              {{ t('hideTitleOnly') }}
            </button>
            <button
              class="hide-mode-btn"
              :class="{ active: decorativeTextConfig?.hideMode === 'bg' }"
              @click="handleUpdateHideMode('bg')"
            >
              {{ t('hideBgOnly') }}
            </button>
            <button
              class="hide-mode-btn"
              :class="{ active: decorativeTextConfig?.hideMode === 'bgAndTitle' }"
              @click="handleUpdateHideMode('bgAndTitle')"
            >
              {{ t('hideBgAndTitle') }}
            </button>
          </div>
        </div>
      </div>

      <template v-if="widget.type === 'decorativeText'">
        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="decorativeTextConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="decorativeTextConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('textColor') }}</label>
            <div class="color-picker-row">
              <label class="theme-color-pick text-color-pick">
                <input
                  :value="decorativeTextConfig?.textColor"
                  @input="handleUpdateTextColor(inputValue($event))"
                  type="color"
                />
                <div
                  class="theme-color"
                  :style="{ backgroundColor: decorativeTextConfig?.textColor }"
                ></div>
              </label>
              <span class="color-rgb-value">{{ hexToRgb(decorativeTextConfig?.textColor || '#333333') }}</span>
            </div>
          </div>

          <div class="config-item">
            <label>{{ t('fontSize') }}</label>
            <input
              :value="decorativeTextConfig?.fontSize"
              @input="handleUpdateFontSize(Number(inputValue($event)))"
              type="number"
              min="12"
              max="72"
              class="config-input"
            />
          </div>

          <div class="config-item">
            <label>{{ t('fontWeight') }}</label>
            <div class="orientation-toggle">
              <button
                class="orientation-btn"
                :class="{ active: decorativeTextConfig?.fontWeight !== 'bold' }"
                @click="handleUpdateFontWeight('normal')"
              >
                {{ t('fontWeightNormal') }}
              </button>
              <button
                class="orientation-btn"
                :class="{ active: decorativeTextConfig?.fontWeight === 'bold' }"
                @click="handleUpdateFontWeight('bold')"
              >
                {{ t('fontWeightBold') }}
              </button>
            </div>
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('contentTitle') }}</div>
          
          <div class="config-item">
            <label>{{ t('textContent') }}</label>
            <textarea
              :value="decorativeTextConfig?.content"
              @input="handleUpdateContent(inputValue($event))"
              class="config-input"
              rows="4"
              :placeholder="t('textContentPlaceholder')"
            ></textarea>
          </div>
        </div>

        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('hideOptionsInfo') }}</span>
          </div>
          <div class="info-content">
            <p><b>{{ t('hideInfo1') }}</b></p>
            <p><b>{{ t('hideInfo2') }}</b></p>
            <p><b>{{ t('hideInfo3') }}</b></p>
            <p><b>{{ t('hideInfo4') }}</b></p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'light'">
        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="lightConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="lightConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              class="config-input"
            />
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('colorConfig') }}</div>
          
          <div class="theme-list">
            <div
              v-for="(colorItem, index) in lightConfig?.colors"
              :key="colorItem.id"
              class="theme-item"
            >
              <div class="theme-row">
                <div class="color-picker-row">
                  <label class="theme-color-pick text-color-pick">
                    <input
                      type="color"
                      :value="colorItem.color"
                      @input="handleUpdateLightColor(index, { color: inputValue($event) })"
                    />
                    <div class="theme-color" :style="{ backgroundColor: colorItem.color }"></div>
                  </label>
                </div>
                <input
                  :value="colorItem.matchValue"
                  @input="handleUpdateLightColor(index, { matchValue: inputValue($event) })"
                  type="text"
                  :placeholder="t('matchValuePlaceholder')"
                  class="theme-input"
                />
                <button
                  v-if="lightConfig?.colors && lightConfig.colors.length > 1"
                  class="remove-theme-btn"
                  @click="handleRemoveLightColor(index)"
                >
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#999" stroke-width="2">
                    <path d="M18 6L6 18"/>
                    <path d="M6 6l12 12"/>
                  </svg>
                </button>
              </div>
            </div>
          </div>
          
          <button class="add-theme-btn" @click="handleAddLightColor">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <path d="M12 5v14M5 12h14"/>
            </svg>
            <span>{{ t('addColor') }}</span>
          </button>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('usage') }}</span>
          </div>
          <div class="info-content">
            <p>{{ t('lightUsage1') }}</p>
            <p>{{ t('lightUsage2') }}</p>
            <p>{{ t('lightUsage3') }}</p>
            <p>{{ t('lightUsage4') }}</p>
            <p>{{ t('lightUsage5') }}</p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'image'">
        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="imageConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="imageConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              class="config-input"
            />
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('imageImport') }}</div>
          
          <div class="config-item">
            <div class="image-upload-row">
              <button class="image-upload-btn" @click="imageFileInput?.click()">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                  <path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4M7 10l5 5 5-5M12 15V3"/>
                </svg>
                {{ t('selectImage') }}
              </button>
              <input
                ref="imageFileInput"
                type="file"
                accept="image/jpeg,image/png,image/gif,image/svg+xml,image/webp,.jpg,.jpeg,.png,.gif,.svg,.webp"
                class="image-file-input-hidden"
                @change="handleImageUpload"
              />
              <span v-if="imageConfig?.imageName" class="image-name">{{ imageConfig?.imageName }}</span>
              <span v-else class="image-name-placeholder">{{ t('noImageSelected') }}</span>
            </div>
          </div>

          <div class="image-format-hint">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#4caf50" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('imageFormatHint') }}</span>
          </div>
        </div>

        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('usage') }}</span>
          </div>
          <div class="info-content">
            <p>{{ t('imageUsage1') }}</p>
            <p>{{ t('imageUsage2') }}</p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'lineChart'">
        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="lineChartConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              min="200"
              max="800"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="lineChartConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              min="150"
              max="600"
              class="config-input"
            />
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('displayMode') }}</div>
          
          <div class="config-item">
            <select
              :value="lineChartConfig?.displayMode"
              @change="handleUpdateDisplayMode(inputValue($event))"
              class="config-input"
            >
              <option value="multiTopic">{{ t('multiTopicMode') }}</option>
              <option value="singleTopic">{{ t('singleTopicMode') }}</option>
            </select>
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('dataSection') }}</div>
          
          <div class="config-item">
            <label>{{ t('yAxisUnit') }}</label>
            <input
              :value="lineChartConfig?.yAxisUnit"
              @input="handleUpdateYAxisUnit(inputValue($event))"
              type="text"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('count') }}</label>
            <select
              :value="lineChartConfig?.maxDataPoints"
              @change="handleUpdateMaxDataPoints(Number(inputValue($event)))"
              class="config-input"
            >
              <option :value="10">10</option>
              <option :value="30">30</option>
              <option :value="50">50</option>
              <option :value="100">100</option>
            </select>
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('lineConfig') }}</div>
          
          <div class="theme-list">
            <div
              v-for="(theme, index) in lineChartConfig?.themes"
              :key="theme.id"
              class="theme-item"
            >
              <div class="theme-row">
                <div class="color-picker-row">
                  <label class="theme-color-pick text-color-pick">
                    <input
                      type="color"
                      :value="theme.color"
                      @input="handleUpdateTheme(index, { color: inputValue($event) })"
                    />
                    <div class="theme-color" :style="{ backgroundColor: theme.color }"></div>
                  </label>
                </div>
                <input
                  :value="theme.name"
                  @input="handleUpdateTheme(index, { name: inputValue($event) })"
                  type="text"
                  :placeholder="t('lineNamePlaceholder')"
                  class="theme-input"
                />
                <button
                  v-if="lineChartConfig?.themes.length && lineChartConfig.themes.length > 1"
                  class="remove-theme-btn"
                  @click="handleRemoveTheme(index)"
                >
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#999" stroke-width="2">
                    <path d="M18 6L6 18"/>
                    <path d="M6 6l12 12"/>
                  </svg>
                </button>
              </div>
              <input
                v-if="lineChartConfig?.displayMode === 'multiTopic'"
                :value="theme.topic"
                @input="handleUpdateTheme(index, { topic: inputValue($event) })"
                type="text"
                :placeholder="t('topicPlaceholder')"
                class="theme-input"
              />
            </div>
          </div>
          
          <button class="add-theme-btn" @click="handleAddTheme">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <path d="M12 5v14M5 12h14"/>
            </svg>
            <span>{{ t('addLine') }}</span>
          </button>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#4caf50" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('sendFormatInfo') }}</span>
          </div>
          <div class="info-content">
            <p v-html="lineChartConfig?.displayMode === 'multiTopic' ? t('lineMultiTopicInfo') : t('lineSingleTopicInfo')"></p>
          </div>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('widgetInfo') }}</span>
          </div>
          <div class="info-content">
            <p v-html="t('lineWidgetInfo')"></p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'barChart'">
        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="barChartConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              min="200"
              max="800"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="barChartConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              min="150"
              max="600"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('barColor') }}</label>
            <div class="color-picker-row">
              <label class="theme-color-pick text-color-pick">
                <input
                  :value="barChartConfig?.color"
                  @input="handleUpdateColor(inputValue($event))"
                  type="color"
                />
                <div
                  class="theme-color"
                  :style="{ backgroundColor: barChartConfig?.color }"
                ></div>
              </label>
              <span class="color-rgb-value">{{ hexToRgb(barChartConfig?.color || '#5c9ce6') }}</span>
            </div>
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('dataSection') }}</div>
          
          <div class="config-item">
            <label>{{ t('labelText') }}</label>
            <input
              :value="barChartConfig?.labelText"
              @input="handleUpdateLabelText(inputValue($event))"
              type="text"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('yAxisUnit') }}</label>
            <input
              :value="barChartConfig?.yAxisUnit"
              @input="handleUpdateYAxisUnit(inputValue($event))"
              type="text"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('count') }}</label>
            <select
              :value="barChartConfig?.maxDataPoints"
              @change="handleUpdateMaxDataPoints(Number(inputValue($event)))"
              class="config-input"
            >
              <option :value="10">10</option>
              <option :value="30">30</option>
              <option :value="50">50</option>
              <option :value="100">100</option>
            </select>
          </div>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#4caf50" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('sendFormatInfo') }}</span>
          </div>
          <div class="info-content">
            <p v-html="t('barSendInfo')"></p>
          </div>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('widgetInfo') }}</span>
          </div>
          <div class="info-content">
            <p v-html="t('barWidgetInfo')"></p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'miniArea'">
        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="miniAreaConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              min="150"
              max="400"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="miniAreaConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              min="100"
              max="300"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('lineColor') }}</label>
            <div class="color-picker-row">
              <label class="theme-color-pick text-color-pick">
                <input
                  :value="miniAreaConfig?.color"
                  @input="handleUpdateColor(inputValue($event))"
                  type="color"
                />
                <div
                  class="theme-color"
                  :style="{ backgroundColor: miniAreaConfig?.color }"
                ></div>
              </label>
              <span class="color-rgb-value">{{ hexToRgb(miniAreaConfig?.color || '#4caf50') }}</span>
            </div>
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('dataSection') }}</div>
          
          <div class="config-item">
            <label>{{ t('labelText') }}</label>
            <input
              :value="miniAreaConfig?.labelText"
              @input="handleUpdateLabelText(inputValue($event))"
              type="text"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('yAxisUnit') }}</label>
            <input
              :value="miniAreaConfig?.unit"
              @input="handleUpdateUnit(inputValue($event))"
              type="text"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('count') }}</label>
            <select
              :value="miniAreaConfig?.maxDataPoints"
              @change="handleUpdateMaxDataPoints(Number(inputValue($event)))"
              class="config-input"
            >
              <option :value="10">10</option>
              <option :value="30">30</option>
              <option :value="50">50</option>
              <option :value="100">100</option>
            </select>
          </div>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#4caf50" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('sendFormatInfo') }}</span>
          </div>
          <div class="info-content">
            <p v-html="t('miniAreaSendInfo')"></p>
          </div>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('widgetInfo') }}</span>
          </div>
          <div class="info-content">
            <p v-html="t('miniAreaWidgetInfo')"></p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'button'">
        <div class="config-section">
          <div class="section-header">{{ t('displayMode') }}</div>
          
          <div class="config-item">
            <select
              :value="buttonConfig?.displayMode"
              @change="handleUpdateButtonDisplayMode(inputValue($event))"
              class="config-input"
            >
              <option value="button">{{ t('pureButtonMode') }}</option>
              <option value="image">{{ t('imageButtonMode') }}</option>
            </select>
          </div>
        </div>

        <div class="config-section">
          <div class="section-header">{{ t('connection') }}</div>
          
          <div class="config-item">
            <label>Topic</label>
            <input
              :value="getTopic(widget.config)"
              @input="emit('update', { topic: inputValue($event) })"
              type="text"
              class="config-input"
              :placeholder="t('topicPlaceholder')"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('sendContent') }}</label>
            <input
              :value="buttonConfig?.sendContent"
              @input="handleUpdateSendContent(inputValue($event))"
              type="text"
              class="config-input"
            />
          </div>
        </div>

        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="buttonConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              min="80"
              max="400"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="buttonConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              min="80"
              max="400"
              class="config-input"
            />
          </div>
        </div>
        
        <div class="config-section" v-if="buttonConfig?.displayMode !== 'image'">
          <div class="section-header">{{ t('contentTitle') }}</div>
          
          <div class="config-item">
            <label>{{ t('buttonText') }}</label>
            <input
              :value="buttonConfig?.buttonText"
              @input="handleUpdateButtonText(inputValue($event))"
              type="text"
              class="config-input"
            />
          </div>
        </div>

        <div class="config-section" v-if="buttonConfig?.displayMode === 'image'">
          <div class="section-header">{{ t('imageImport') }}</div>
          
          <div class="config-item">
            <div class="image-upload-row">
              <button class="image-upload-btn" @click="buttonImageFileInput?.click()">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                  <path d="M21 15v4a2 2 0 01-2 2H5a2 2 0 01-2-2v-4M7 10l5 5 5-5M12 15V3"/>
                </svg>
                {{ t('selectImage') }}
              </button>
              <input
                ref="buttonImageFileInput"
                type="file"
                accept="image/jpeg,image/png,image/gif,image/svg+xml,image/webp,.jpg,.jpeg,.png,.gif,.svg,.webp"
                class="image-file-input-hidden"
                @change="handleButtonImageUpload"
              />
              <span v-if="buttonConfig?.imageName" class="image-name">{{ buttonConfig?.imageName }}</span>
              <span v-else class="image-name-placeholder">{{ t('noImageSelected') }}</span>
            </div>
          </div>

          <div class="image-format-hint">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#4caf50" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('imageFormatHint') }}</span>
          </div>
        </div>
        
        <div class="info-section" v-if="buttonConfig?.displayMode !== 'image'">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#4caf50" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('whatToSend') }}</span>
          </div>
          <div class="info-content">
            <p>{{ t('buttonInfo') }}</p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'switch'">
        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="switchConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              min="80"
              max="400"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="switchConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              min="80"
              max="400"
              class="config-input"
            />
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('switchDisplay') }}</div>
          
          <div class="config-item">
            <label>{{ t('onDisplayLabel') }}</label>
            <input
              :value="switchConfig?.onDisplay"
              @input="handleUpdateOnDisplay(inputValue($event))"
              type="text"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('offDisplayLabel') }}</label>
            <input
              :value="switchConfig?.offDisplay"
              @input="handleUpdateOffDisplay(inputValue($event))"
              type="text"
              class="config-input"
            />
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('sendSection') }}</div>

          <div class="config-item">
            <label>Topic</label>
            <input
              :value="getTopic(widget.config)"
              @input="emit('update', { topic: inputValue($event) })"
              type="text"
              class="config-input"
              :placeholder="t('topicPlaceholder')"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('onSendLabel') }}</label>
            <input
              :value="switchConfig?.onSend"
              @input="handleUpdateOnSend(inputValue($event))"
              type="text"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('offSendLabel') }}</label>
            <input
              :value="switchConfig?.offSend"
              @input="handleUpdateOffSend(inputValue($event))"
              type="text"
              class="config-input"
            />
          </div>
        </div>
        
        <div class="info-section warning">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#ff9800" stroke-width="2">
              <path d="M12 9v2m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
            </svg>
            <span>{{ t('notice') }}</span>
          </div>
          <div class="info-content">
            <p v-html="t('switchNotice')"></p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'slider'">
        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="sliderConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              min="200"
              max="600"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="sliderConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              min="80"
              max="200"
              class="config-input"
            />
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('dataRange') }}</div>
          
          <div class="config-item">
            <label>{{ t('minValue') }}</label>
            <input
              :value="sliderConfig?.minValue"
              @input="handleUpdateMinValue(Number(inputValue($event)))"
              type="number"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('maxValue') }}</label>
            <input
              :value="sliderConfig?.maxValue"
              @input="handleUpdateMaxValue(Number(inputValue($event)))"
              type="number"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('step') }}</label>
            <input
              :value="sliderConfig?.step"
              @input="handleUpdateStep(Number(inputValue($event)))"
              type="number"
              class="config-input"
            />
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('quickSet') }}</div>
          <div class="config-item">
            <label>{{ t('setValue') }}</label>
            <input
              v-model="jumpInput"
              @keyup.enter="handleJumpValue"
              @blur="handleJumpValue"
              type="number"
              :placeholder="t('setValuePlaceholder')"
              class="config-input"
            />
          </div>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('note') }}</span>
          </div>
          <div class="info-content">
            <p>{{ t('sliderNote') }}</p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'text'">
        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="textConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              min="120"
              max="600"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="textConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              min="150"
              max="600"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('textColor') }}</label>
            <div class="color-picker-row">
              <label class="theme-color-pick text-color-pick">
                <input
                  :value="textConfig?.textColor"
                  @input="handleUpdateTextColor(inputValue($event))"
                  type="color"
                />
                <div
                  class="theme-color"
                  :style="{ backgroundColor: textConfig?.textColor }"
                ></div>
              </label>
              <span class="color-rgb-value">{{ hexToRgb(textConfig?.textColor || '#333333') }}</span>
            </div>
          </div>
        </div>

        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('note') }}</span>
          </div>
          <div class="info-content">
            <p>{{ t('textNote') }}</p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'textarea'">
        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="textConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="textConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              class="config-input"
            />
          </div>
        </div>

        <div class="config-section">
          <div class="section-header">{{ t('displayMode') }}</div>
          
          <div class="config-item">
            <select
              :value="textConfig?.displayMode || 'multiTopic'"
              @change="handleUpdateTextareaDisplayMode(inputValue($event))"
              class="config-input"
            >
              <option value="multiTopic">{{ t('multiTopicMode') }}</option>
              <option value="singleTopic">{{ t('singleTopicMode') }}</option>
            </select>
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('themeConfig') }}</div>
          <div class="theme-list">
            <div
              v-for="(theme, index) in textConfig?.themes"
              :key="theme.id"
              class="theme-item"
            >
              <div class="theme-row">
                <label class="theme-color-pick">
                  <input
                    type="color"
                    :value="theme.color"
                    @input="handleUpdateTheme(index, { color: inputValue($event) })"
                  />
                  <div
                    class="theme-color"
                    :style="{ backgroundColor: theme.color }"
                  ></div>
                </label>
                <input
                  :value="theme.name"
                  @input="handleUpdateTheme(index, { name: inputValue($event) })"
                  type="text"
                  :placeholder="t('namePlaceholder')"
                  class="theme-input"
                />
                <button
                  v-if="textConfig?.themes?.length && textConfig.themes.length > 1"
                  class="remove-theme-btn"
                  @click="handleRemoveTheme(index)"
                >
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#999" stroke-width="2">
                    <path d="M18 6L6 18"/>
                    <path d="M6 6l12 12"/>
                  </svg>
                </button>
              </div>
              <input
                v-if="textConfig?.displayMode === 'multiTopic'"
                :value="theme.topic"
                @input="handleUpdateTheme(index, { topic: inputValue($event) })"
                type="text"
                :placeholder="t('topicPlaceholder')"
                class="theme-input"
              />
            </div>
          </div>
          <button
            class="add-theme-btn"
            @click="handleAddTheme"
          >
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <path d="M12 5v14M5 12h14"/>
            </svg>
            <span>{{ t('addTopic') }}</span>
          </button>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#4caf50" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('sendFormatInfo') }}</span>
          </div>
          <div class="info-content">
            <p v-if="textConfig?.displayMode === 'multiTopic'" v-html="t('textareaMultiTopicInfo')"></p>
            <p v-else v-html="t('textareaSingleTopicInfo')"></p>
          </div>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('widgetInfo') }}</span>
          </div>
          <div class="info-content">
            <p v-html="t('textareaWidgetInfo')"></p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'input'">
        <div class="config-section">
          <div class="section-header">{{ t('appearance') }}</div>
          
          <div class="config-item">
            <label>{{ t('widgetWidth') }}</label>
            <input
              :value="inputConfig?.width"
              @input="handleUpdateWidth(Number(inputValue($event)))"
              type="number"
              min="150"
              max="600"
              class="config-input"
            />
          </div>
          
          <div class="config-item">
            <label>{{ t('widgetHeight') }}</label>
            <input
              :value="inputConfig?.height"
              @input="handleUpdateHeight(Number(inputValue($event)))"
              type="number"
              min="60"
              max="200"
              class="config-input"
            />
          </div>
        </div>
        
        <div class="config-section">
          <div class="section-header">{{ t('configSection') }}</div>
          
          <div class="config-item">
            <label>{{ t('placeholderLabel') }}</label>
            <input
              :value="inputConfig?.placeholder"
              @input="emit('update', { placeholder: inputValue($event) })"
              type="text"
              class="config-input"
              :placeholder="t('placeholderHint')"
            />
          </div>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('usage') }}</span>
          </div>
          <div class="info-content">
            <p v-html="t('inputUsage')"></p>
          </div>
        </div>
      </template>

      <template v-if="widget.type === 'radio'">
        <div class="config-section">
          <div class="section-header">{{ t('optionConfig') }}</div>
          
          <div class="theme-list">
            <div
              v-for="(option, index) in radioConfig?.options || []"
              :key="index"
              class="theme-item radio-item-horizontal"
            >
              <input
                :value="option.label"
                @input="handleUpdateRadioOption(index, 'label', inputValue($event))"
                type="text"
                :placeholder="t('optionNamePlaceholder')"
                class="theme-input"
                :class="(radioConfig?.options?.length || 0) === 1 ? 'radio-input-single' : 'radio-input'"
              />
              <input
                :value="option.value"
                @input="handleUpdateRadioOption(index, 'value', inputValue($event))"
                type="text"
                :placeholder="t('sendValuePlaceholder')"
                class="theme-input"
                :class="(radioConfig?.options?.length || 0) === 1 ? 'radio-input-single' : 'radio-input'"
              />
              <button
                v-if="(radioConfig?.options?.length || 0) > 2"
                class="remove-theme-btn"
                @click="handleRemoveRadioOption(index)"
              >
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#999" stroke-width="2">
                  <path d="M18 6L6 18"/>
                  <path d="M6 6l12 12"/>
                </svg>
              </button>
            </div>
          </div>
          
          <button class="add-theme-btn" @click="handleAddRadioOption">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <path d="M12 5v14M5 12h14"/>
            </svg>
            <span>{{ t('addOption') }}</span>
          </button>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#4caf50" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('whatToSend') }}</span>
          </div>
          <div class="info-content">
            <p>{{ t('radioWhatToSend') }}</p>
          </div>
        </div>
        
        <div class="info-section">
          <div class="info-header">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#1e88e5" stroke-width="2">
              <circle cx="12" cy="12" r="10"/>
              <path d="M12 16v-4M12 8h.01"/>
            </svg>
            <span>{{ t('radioWidgetAction') }}</span>
          </div>
          <div class="info-content">
            <p v-html="t('radioAction')"></p>
          </div>
        </div>
      </template>
      
    <div class="action-section">
        <button
          v-if="!['button', 'switch', 'input', 'radio', 'decorativeText', 'image', 'light'].includes(widget.type)"
          class="clear-data-btn"
          @click="emit('clearData')"
        >
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2">
            <path d="M3 6h18M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2m3 0v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6h14"/>
            <path d="M10 11v6M14 11v6"/>
          </svg>
          <span>{{ t('clearData') }}</span>
        </button>
        <button
          v-if="widget.type === 'image' || (widget.type === 'button' && buttonConfig?.displayMode === 'image')"
          class="clear-data-btn"
          @click="widget.type === 'image' ? handleClearImage() : handleButtonClearImage()"
        >
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2">
            <path d="M3 6h18M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2m3 0v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6h14"/>
            <path d="M10 11v6M14 11v6"/>
          </svg>
          <span>{{ t('clearImage') }}</span>
        </button>
        <button
          v-if="widget.type === 'light'"
          class="force-off-btn"
          @click="handleToggleForceOff"
        >
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round">
            <path d="M18 6L6 18" />
            <path d="M6 6l12 12" />
          </svg>
          <span>{{ t('turnOffLight') }}</span>
        </button>
        <button
          class="remove-btn"
          @click="emit('remove')"
        >
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="2">
            <path d="M3 6h18M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6m3 0V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2"/>
          </svg>
          <span>{{ t('deleteWidget') }}</span>
        </button>
      </div>
    </div>
    
    <div v-else class="panel-content empty-state">
      <svg class="empty-icon" width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="#ddd" stroke-width="1">
        <circle cx="12" cy="12" r="10"/>
        <path d="M12 16v-4M12 8h.01"/>
      </svg>
      <p>{{ t('selectWidgetHint') }}</p>
    </div>
  </aside>
</template>

<style scoped>
.sidebar-right {
  width: 260px;
  background: #fff;
  border-left: 1px solid #e0e0e0;
  display: flex;
  flex-direction: column;
  height: 100%;
}

.panel-header {
  background: linear-gradient(135deg, #5c9ce6 0%, #4a8fd4 100%);
  padding: 12px 16px;
  color: #fff;
}

.panel-title {
  font-size: 14px;
  font-weight: 500;
}

.panel-content {
  flex: 1;
  overflow-y: auto;
  padding: 8px 0 0 0;
}

.panel-content::-webkit-scrollbar {
  width: 8px;
}

.panel-content::-webkit-scrollbar-track {
  background: #e8e8e8;
  border-radius: 4px;
}

.panel-content::-webkit-scrollbar-thumb {
  background: #ffa726;
  border-radius: 4px;
}

.panel-content::-webkit-scrollbar-thumb:hover {
  animation: scrollbar-hover-in 0.3s ease forwards;
}

@keyframes scrollbar-hover-in {
  from { background: #ffa726; }
  to { background: #e65100; }
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  color: #999;
}

.empty-icon {
  margin-bottom: 12px;
}

.empty-state p {
  font-size: 14px;
}

.config-section {
  border-bottom: 1px solid #f0f0f0;
}

.section-header {
  background: #fafafa;
  padding: 8px 16px;
  font-size: 12px;
  color: #666;
  font-weight: 500;
  border-top: 1px solid #f0f0f0;
}

.section-header:first-child {
  border-top: none;
}

.config-item {
  display: flex;
  flex-direction: column;
  padding: 4px 16px;
}

.config-item label {
  font-size: 13px;
  color: #666;
  margin-bottom: 4px;
}

.label-value {
  color: #333;
  font-weight: 500;
}

.config-input {
  padding: 8px 10px;
  border: 1px solid #e0e0e0;
  border-radius: 4px;
  font-size: 13px;
  background: #fff;
  transition: border-color 0.2s;
}

.config-input:focus {
  outline: none;
  border-color: #5c9ce6;
}

.checkbox-item {
  flex-direction: row;
  justify-content: space-between;
  align-items: center;
}

.checkbox {
  width: 16px;
  height: 16px;
  cursor: pointer;
}

.topic-select {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 8px 10px;
  background: #f5f5f5;
  border-radius: 4px;
  color: #999;
  font-size: 13px;
  cursor: pointer;
}

.select-arrow {
  flex-shrink: 0;
}

.theme-list {
  padding: 10px 16px;
}

.theme-item {
  display: flex;
  flex-direction: column;
  gap: 6px;
  margin-bottom: 12px;
  padding: 10px;
  background: #f9f9f9;
  border-radius: 6px;
  min-width: 0;
  overflow: hidden;
}

.theme-row {
  display: flex;
  align-items: center;
  gap: 8px;
  min-width: 0;
}

.theme-color-pick {
  position: relative;
  cursor: pointer;
  flex-shrink: 0;
  transition: transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.theme-color-pick:active {
  transform: scale(0.85);
}

.theme-color-pick input[type="color"] {
  position: absolute;
  opacity: 0;
  width: 0;
  height: 0;
  pointer-events: none;
}

.theme-color {
  width: 16px;
  height: 16px;
  border-radius: 4px;
  flex-shrink: 0;
}

.text-color-pick {
  display: inline-block;
  width: 24px;
  height: 24px;
}

.text-color-pick .theme-color {
  width: 24px;
  height: 24px;
  border-radius: 6px;
  border: 2px solid #e0e0e0;
}

.color-picker-row {
  display: flex;
  align-items: center;
  gap: 10px;
}

.color-rgb-value {
  font-size: 13px;
  color: #444;
  font-family: monospace;
  font-weight: 600;
}

.theme-input {
  flex: 1;
  min-width: 0;
  padding: 6px 8px;
  border: 1px solid #e0e0e0;
  border-radius: 4px;
  font-size: 12px;
}

.remove-theme-btn {
  background: none;
  border: none;
  cursor: pointer;
  padding: 4px;
  flex-shrink: 0;
  opacity: 0.6;
  transition: opacity 0.2s, transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.remove-theme-btn:hover {
  opacity: 1;
}

.remove-theme-btn:active {
  transform: scale(0.85);
}

.radio-item-horizontal {
  flex-direction: row;
  align-items: center;
}

.radio-input-single {
  width: 50%;
  flex: none;
}

.radio-input {
  width: calc(50% - 12px);
  flex: none;
  padding: 6px 8px;
  font-size: 12px;
}

.orientation-toggle {
  display: flex;
  gap: 8px;
  margin-top: 4px;
}

.orientation-btn {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 6px 12px;
  border: 1px solid #ccc;
  border-radius: 6px;
  background: #fff;
  cursor: pointer;
  color: #666;
  font-size: 12px;
  transition: all 0.2s, transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.orientation-btn:hover {
  border-color: #1e88e5;
  color: #1e88e5;
}

.orientation-btn:active {
  transform: scale(0.93);
}

.orientation-btn.active {
  border-color: #1e88e5;
  background: #1e88e5;
  color: #fff;
}

.hide-mode-toggle {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 4px;
}

.hide-mode-btn {
  flex: 1;
  min-width: 80px;
  padding: 6px 10px;
  border: 1px solid #ccc;
  border-radius: 6px;
  background: #fff;
  cursor: pointer;
  color: #666;
  font-size: 12px;
  transition: all 0.2s, transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.hide-mode-btn:hover {
  border-color: #1e88e5;
  color: #1e88e5;
}

.hide-mode-btn:active {
  transform: scale(0.93);
}

.hide-mode-btn.active {
  border-color: #1e88e5;
  background: #1e88e5;
  color: #fff;
}

.add-theme-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  width: calc(100% - 32px);
  margin: 0 16px 12px;
  padding: 8px;
  border: 1px dashed #ccc;
  border-radius: 6px;
  background: none;
  cursor: pointer;
  color: #5c9ce6;
  font-size: 13px;
  transition: all 0.2s, transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.add-theme-btn:hover {
  border-color: #5c9ce6;
  background: rgba(92, 156, 230, 0.06);
}

.add-theme-btn:active {
  transform: scale(0.95);
}

.info-section {
  margin: 12px 16px;
  background: #e8f5e9;
  border-radius: 4px;
  overflow: hidden;
}

.info-section.warning {
  background: #fff3e0;
}

.info-header {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 10px 12px;
  font-size: 13px;
  font-weight: 500;
  color: #2e7d32;
  background: rgba(76, 175, 80, 0.1);
}

.info-section.warning .info-header {
  color: #e65100;
  background: rgba(255, 152, 0, 0.1);
}

.info-content {
  padding: 10px 12px;
}

.info-content p {
  font-size: 12px;
  color: #555;
  line-height: 1.6;
  margin: 0;
}

.info-content code {
  background: rgba(0, 0, 0, 0.08);
  padding: 2px 4px;
  border-radius: 2px;
  font-size: 11px;
  color: #c7254e;
}

.color-picker-wrap {
  display: flex;
  align-items: center;
  gap: 10px;
}

.color-input {
  width: 48px;
  height: 32px;
  border: none;
  cursor: pointer;
  border-radius: 4px;
}

.color-value {
  font-size: 12px;
  color: #666;
  font-family: monospace;
}

.action-section {
  padding: 8px 12px;
  border-top: 1px solid #f0f0f0;
}

.remove-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 4px;
  width: 100%;
  padding: 8px;
  border: none;
  border-radius: 6px;
  background: #ef5350;
  color: #fff;
  font-size: 12px;
  cursor: pointer;
  transition: all 0.2s, transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
  font-weight: 500;
}

.remove-btn:hover {
  opacity: 0.88;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
}

.remove-btn:active {
  transform: scale(0.95);
}

.clear-data-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 4px;
  width: 100%;
  padding: 8px;
  border: none;
  border-radius: 6px;
  background: #ffa726;
  color: #fff;
  font-size: 12px;
  cursor: pointer;
  transition: all 0.2s, transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
  margin-bottom: 4px;
  font-weight: 500;
}

.clear-data-btn:hover {
  opacity: 0.88;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
}

.clear-data-btn:active {
  transform: scale(0.95);
}

.force-off-btn {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 4px;
  width: 100%;
  padding: 8px;
  border: none;
  border-radius: 6px;
  background: #5c9ce6;
  color: #fff;
  font-size: 12px;
  cursor: pointer;
  transition: all 0.2s, transform 0.15s cubic-bezier(0.34, 1.56, 0.64, 1);
  margin-bottom: 4px;
  font-weight: 500;
}

.force-off-btn:hover {
  opacity: 0.88;
  box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
}

.force-off-btn:active {
  transform: scale(0.95);
}

.image-upload-row {
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.image-upload-btn {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 7px 14px;
  border: 1px solid #1e88e5;
  border-radius: 6px;
  background: #e3f2fd;
  color: #1e88e5;
  font-size: 13px;
  cursor: pointer;
  transition: background 0.15s;
  align-self: flex-start;
}

.image-upload-btn:hover {
  background: #bbdefb;
}

.image-file-input-hidden {
  display: none;
}

.image-name {
  font-size: 11px;
  color: #64b5f6;
  word-break: break-all;
}

.image-name-placeholder {
  font-size: 11px;
  color: #bbb;
}

.image-format-hint {
  display: inline-flex;
  align-items: flex-start;
  gap: 6px;
  padding: 8px 10px;
  margin: 0 16px 12px;
  background: #e8f5e9;
  border: 1px solid #c8e6c9;
  border-radius: 6px;
  font-size: 11px;
  color: #2e7d32;
  line-height: 1.5;
  max-width: calc(100% - 32px);
  box-sizing: border-box;
}

.image-format-hint svg {
  flex-shrink: 0;
  margin-top: 1px;
}
</style>
/**
 * Tailwind CSS Configuration Extension
 * 16Personalities-inspired Design System
 *
 * Usage: Import this config in your tailwind.config.js
 *
 * Example:
 * const designTokens = require('./tokens/generated/tailwind.config.js');
 * module.exports = {
 *   theme: {
 *     extend: designTokens.theme.extend
 *   }
 * }
 */

module.exports = {
  theme: {
    extend: {
      /* ============================================
         COLORS
         ============================================ */
      colors: {
        // Gray Scale
        gray: {
          50: '#FAFBFC',
          100: '#F4F5F7',
          200: '#E8EAED',
          300: '#D1D5DB',
          400: '#9CA3AF',
          500: '#6B7280',
          600: '#4B5563',
          700: '#374151',
          800: '#1F2937',
          900: '#111827',
        },

        // Primary - Indigo
        primary: {
          50: '#EEF2FF',
          100: '#E0E7FF',
          200: '#C7D2FE',
          300: '#A5B4FC',
          400: '#818CF8',
          500: '#6366F1',
          600: '#4F46E5',
          700: '#4338CA',
          800: '#3730A3',
          900: '#312E81',
          DEFAULT: '#6366F1',
        },

        // Secondary - Purple
        secondary: {
          50: '#F5F3FF',
          100: '#EDE9FE',
          200: '#DDD6FE',
          300: '#C4B5FD',
          400: '#A78BFA',
          500: '#8B5CF6',
          600: '#7C3AED',
          700: '#6D28D9',
          800: '#5B21B6',
          900: '#4C1D95',
          DEFAULT: '#8B5CF6',
        },

        // Accent Colors
        accent: {
          teal: {
            400: '#2DD4BF',
            500: '#14B8A6',
            600: '#0D9488',
          },
          amber: {
            400: '#FBBF24',
            500: '#F59E0B',
            600: '#D97706',
          },
          rose: {
            400: '#FB7185',
            500: '#F43F5E',
            600: '#E11D48',
          },
          sky: {
            400: '#38BDF8',
            500: '#0EA5E9',
            600: '#0284C7',
          },
        },

        // 16Personalities Type Colors
        personality: {
          analyst: '#88619A',
          diplomat: '#33A474',
          sentinel: '#4298B4',
          explorer: '#E4AE3A',
        },

        // Status Colors
        success: {
          light: '#D1FAE5',
          DEFAULT: '#10B981',
          dark: '#059669',
        },
        warning: {
          light: '#FEF3C7',
          DEFAULT: '#F59E0B',
          dark: '#D97706',
        },
        error: {
          light: '#FEE2E2',
          DEFAULT: '#EF4444',
          dark: '#DC2626',
        },
        info: {
          light: '#DBEAFE',
          DEFAULT: '#3B82F6',
          dark: '#2563EB',
        },
      },

      /* ============================================
         TYPOGRAPHY
         ============================================ */
      fontFamily: {
        heading: ['Inter', '-apple-system', 'BlinkMacSystemFont', 'Segoe UI', 'Roboto', 'sans-serif'],
        body: ['Inter', '-apple-system', 'BlinkMacSystemFont', 'Segoe UI', 'Roboto', 'sans-serif'],
        mono: ['JetBrains Mono', 'Fira Code', 'SF Mono', 'Consolas', 'monospace'],
      },

      fontSize: {
        'xs': ['0.75rem', { lineHeight: '1rem' }],      // 12px
        'sm': ['0.875rem', { lineHeight: '1.25rem' }],  // 14px
        'base': ['1rem', { lineHeight: '1.5rem' }],     // 16px
        'lg': ['1.125rem', { lineHeight: '1.75rem' }],  // 18px
        'xl': ['1.25rem', { lineHeight: '1.75rem' }],   // 20px
        '2xl': ['1.5rem', { lineHeight: '2rem' }],      // 24px
        '3xl': ['1.875rem', { lineHeight: '2.25rem' }], // 30px
        '4xl': ['2.25rem', { lineHeight: '2.5rem' }],   // 36px
        '5xl': ['3rem', { lineHeight: '1.25' }],        // 48px
        '6xl': ['3.75rem', { lineHeight: '1.1' }],      // 60px
      },

      lineHeight: {
        'none': '1',
        'tight': '1.25',
        'snug': '1.375',
        'normal': '1.5',
        'relaxed': '1.625',
        'loose': '2',
      },

      letterSpacing: {
        'tighter': '-0.05em',
        'tight': '-0.025em',
        'normal': '0',
        'wide': '0.025em',
        'wider': '0.05em',
        'widest': '0.1em',
      },

      /* ============================================
         SPACING
         ============================================ */
      spacing: {
        '0': '0',
        'px': '1px',
        '0.5': '0.125rem',   // 2px
        '1': '0.25rem',      // 4px
        '1.5': '0.375rem',   // 6px
        '2': '0.5rem',       // 8px
        '2.5': '0.625rem',   // 10px
        '3': '0.75rem',      // 12px
        '4': '1rem',         // 16px
        '5': '1.25rem',      // 20px
        '6': '1.5rem',       // 24px
        '8': '2rem',         // 32px
        '10': '2.5rem',      // 40px
        '12': '3rem',        // 48px
        '16': '4rem',        // 64px
        '20': '5rem',        // 80px
        '24': '6rem',        // 96px
        '32': '8rem',        // 128px
      },

      /* ============================================
         BORDER RADIUS
         ============================================ */
      borderRadius: {
        'none': '0',
        'sm': '0.25rem',     // 4px
        'DEFAULT': '0.5rem', // 8px
        'md': '0.75rem',     // 12px
        'lg': '1rem',        // 16px
        'xl': '1.5rem',      // 24px
        '2xl': '2rem',       // 32px
        'full': '9999px',
      },

      /* ============================================
         BOX SHADOWS
         ============================================ */
      boxShadow: {
        'none': 'none',
        'xs': '0 1px 2px 0 rgba(0, 0, 0, 0.05)',
        'sm': '0 1px 3px 0 rgba(0, 0, 0, 0.1), 0 1px 2px -1px rgba(0, 0, 0, 0.1)',
        'DEFAULT': '0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -2px rgba(0, 0, 0, 0.1)',
        'md': '0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -4px rgba(0, 0, 0, 0.1)',
        'lg': '0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.1)',
        'xl': '0 25px 50px -12px rgba(0, 0, 0, 0.25)',
        'inner': 'inset 0 2px 4px 0 rgba(0, 0, 0, 0.05)',
        'focus': '0 0 0 3px rgba(99, 102, 241, 0.4)',
        'focus-error': '0 0 0 3px rgba(239, 68, 68, 0.4)',
      },

      /* ============================================
         SCREENS (Breakpoints)
         ============================================ */
      screens: {
        'xs': '320px',
        'sm': '640px',
        'md': '768px',
        'lg': '1024px',
        'xl': '1280px',
        '2xl': '1536px',
      },

      /* ============================================
         CONTAINER
         ============================================ */
      container: {
        center: true,
        padding: {
          DEFAULT: '1rem',
          sm: '1.5rem',
          lg: '2rem',
        },
      },

      maxWidth: {
        'container-sm': '640px',
        'container-md': '768px',
        'container-lg': '1024px',
        'container-xl': '1200px',
      },

      /* ============================================
         TRANSITIONS
         ============================================ */
      transitionDuration: {
        'fast': '150ms',
        'DEFAULT': '200ms',
        'slow': '300ms',
        'slower': '500ms',
      },

      transitionTimingFunction: {
        'DEFAULT': 'ease-out',
        'in-out': 'ease-in-out',
      },

      /* ============================================
         Z-INDEX
         ============================================ */
      zIndex: {
        'dropdown': '10',
        'sticky': '20',
        'fixed': '30',
        'modal-backdrop': '40',
        'modal': '50',
        'popover': '60',
        'tooltip': '70',
      },

      /* ============================================
         OPACITY
         ============================================ */
      opacity: {
        'disabled': '0.5',
        'hover': '0.8',
        'overlay': '0.6',
      },
    },
  },

  /* ============================================
     CUSTOM PLUGINS
     ============================================ */
  plugins: [
    // Custom utilities for personality type colors
    function({ addUtilities }) {
      const personalityUtilities = {
        '.bg-analyst': { backgroundColor: '#88619A' },
        '.bg-diplomat': { backgroundColor: '#33A474' },
        '.bg-sentinel': { backgroundColor: '#4298B4' },
        '.bg-explorer': { backgroundColor: '#E4AE3A' },
        '.text-analyst': { color: '#88619A' },
        '.text-diplomat': { color: '#33A474' },
        '.text-sentinel': { color: '#4298B4' },
        '.text-explorer': { color: '#E4AE3A' },
        '.border-analyst': { borderColor: '#88619A' },
        '.border-diplomat': { borderColor: '#33A474' },
        '.border-sentinel': { borderColor: '#4298B4' },
        '.border-explorer': { borderColor: '#E4AE3A' },
      };
      addUtilities(personalityUtilities);
    },
  ],
};

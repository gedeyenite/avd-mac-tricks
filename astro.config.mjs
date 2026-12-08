// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

// https://astro.build/config
export default defineConfig({
	site: 'https://gedeyenite.github.io',
	base: '/avd-mac-tricks',
	integrations: [
		starlight({
			title: 'AVD on macOS — Field Notes',
			description: 'Personal notes, Karabiner-Elements rules, and Keyboard Maestro recipes for making Microsoft Windows App and Azure Virtual Desktop feel at home on a Mac.',
			social: [
				{ icon: 'github', label: 'GitHub', href: 'https://github.com/gedeyenite/avd-mac-tricks' }
			],
			editLink: {
				baseUrl: 'https://github.com',
			},
			customCss: [
				'./src/styles/custom.css',
			],
			components: {
				Head: './src/components/CustomHead.astro',
				Pagination: './src/components/CommentsPagination.astro',
			},
			sidebar: [
				{
					label: 'Start Here',
					items: [
						{ label: 'The "Weak-Kneed" Guide (Beginner)', slug: 'getting-started/weak-kneed-guide' },
						{ label: 'How This Setup Works', slug: 'getting-started/overview' },
						{ label: 'Why Keyboard Maestro Alone Isn\'t Enough', slug: 'getting-started/hid-problem' },
					],
				},
				{
					label: 'Hardware & Peripherals',
					items: [
						{ label: 'AirPods Audio Routing (SoundSource)', slug: 'hardware/airpods-soundsource' },
						{ label: 'YubiKey PKI & DISA Purebred', slug: 'hardware/yubikey-purebred' },
						{ label: 'Multi-Monitor & Retina Display', slug: 'hardware/multi-monitor-retina' },
					],
				},
				{
					label: 'Karabiner DriverKit Fixes',
					items: [
						{ label: 'Complete Karabiner Config', slug: 'karabiner/complete-config' },
						{ label: 'Left vs. Right Command Split', slug: 'karabiner/command-to-control' },
						{ label: 'Window Snapping & Display Hopping', slug: 'karabiner/window-snapping' },
						{ label: 'Cmd + Tab App Switcher', slug: 'karabiner/cmd-tab-switcher' },
						{ label: 'Shift + Cmd + V Clipboard History', slug: 'karabiner/clipboard-history' },
						{ label: 'macOS Hotkey Pass-Throughs', slug: 'karabiner/global-passthrough' },
						{ label: 'AI-Assisted Config Tweaking', slug: 'karabiner/ai-automated-setup' },
					],
				},
				{
					label: 'Keyboard Maestro Automations',
					items: [
						{ label: 'Overview & Macro Groups', slug: 'keyboard-maestro/overview' },
						{ label: 'Remote Pasting (⌥⌘V)', slug: 'keyboard-maestro/paste-to-avd' },
						{ label: 'Native Swift Text Typer', slug: 'keyboard-maestro/native-swift-typer' },
						{ label: 'Microsoft Teams Workflows', slug: 'keyboard-maestro/teams-workflows' },
						{ label: 'Smart Split Macros (macOS vs AVD)', slug: 'keyboard-maestro/context-aware-macros' },
						{ label: 'Everyday Utilities', slug: 'keyboard-maestro/utilities' },
					],
				},
				{
					label: 'Reference & Community',
					items: [
						{ label: 'Interactive Shortcuts Cheat Sheet', slug: 'reference/cheat-sheet' },
						{ label: 'Downloads & Recommended Apps', slug: 'reference/downloads' },
						{ label: 'Community Tips', slug: 'reference/community-tips' },
						{ label: 'Suggest a Workflow', slug: 'reference/request-workflow' },
						{ label: 'Troubleshooting & FAQ', slug: 'reference/troubleshooting' },
					],
				},
			],
		}),
	],
});

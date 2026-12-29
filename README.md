# red-cat-grub
this is the alpha version for the community forks of this template


A customizable GRUB bootloader theme for Linux.

Designed as a simple starting point for creating your own GRUB bootloader appearance. Fork it, customize it, and make it yours.

## Preview

<!-- Add your GRUB screenshot here -->
![GRUB Theme Preview](assets/preview.png)

## Features

- Customizable background image
- Configurable boot menu layout
- Custom fonts
- Simple installation
- Easy to modify and fork

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/qcold-grub-theme.git
cd qcold-grub-theme
```

### 2. Install the theme

```bash
chmod +x install.sh
sudo ./install.sh
```

### 3. Regenerate GRUB configuration

On Arch Linux:

```bash
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

Reboot to see the changes.

## Customization

### Background

Replace the background image with your own:

```text
assets/background.png
```

Make sure to update the corresponding image path in `theme.txt` if necessary.

### Theme configuration

Edit:

```text
theme/theme.txt
```

You can customize:
- Menu position
- Font size
- Colors
- Boot menu appearance
- Background image

## Compatibility

- GRUB 2
- Linux distributions using GRUB

Installation paths and configuration commands may vary between distributions.

## Uninstallation

```bash
sudo ./uninstall.sh
```

Restore your previous GRUB theme configuration if necessary.

## Contributing

Feel free to fork this repository, customize the theme, and share your modifications.

Pull requests and suggestions are welcome.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.

---

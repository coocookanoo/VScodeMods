#!/bin/bash

# VS Code Wayland Terminal Fix Script
# This script configures your system for proper terminal copy-paste functionality in VS Code on Wayland

echo "=== VS Code Wayland Terminal Fix ==="
echo "Configuring VS Code and system for proper terminal copy-paste functionality..."

# 1. Install wl-clipboard (required for Wayland clipboard integration)
echo "Installing wl-clipboard..."
if ! command -v wl-copy &> /dev/null; then
    sudo dnf install -y wl-clipboard
    echo "✓ wl-clipboard installed"
else
    echo "✓ wl-clipboard already installed"
fi

# 2. Create VS Code settings if they don't exist
VS_CODE_SETTINGS_DIR="$HOME/.config/Code/User"
mkdir -p "$VS_CODE_SETTINGS_DIR"

# Create settings.json with recommended Wayland configurations
cat > "$VS_CODE_SETTINGS_DIR/settings.json" << 'EOF'
{
  "terminal.integrated.gpuAcceleration": "on",
  "terminal.integrated.rendererType": "auto",
  "terminal.integrated.profiles.linux": {
    "bash": {
      "path": "/bin/bash",
      "args": ["--login"]
    },
    "zsh": {
      "path": "/bin/zsh",
      "args": ["--login"]
    }
  },
  "terminal.integrated.defaultProfile.linux": "bash",
  "terminal.integrated.scrollback": 10000,
  "terminal.integrated.tabs.enabled": true,
  "workbench.colorTheme": "Default Dark+",
  "editor.fontFamily": "'Fira Code', 'Droid Sans Mono', 'Courier New', monospace",
  "editor.fontSize": 14,
  "editor.lineHeight": 20
}
EOF
echo "✓ VS Code settings configured"

# 3. Add Wayland environment variables to shell profile
SHELL_PROFILE=""
if [ -f "$HOME/.bashrc" ]; then
    SHELL_PROFILE="$HOME/.bashrc"
elif [ -f "$HOME/.zshrc" ]; then
    SHELL_PROFILE="$HOME/.zshrc"
else
    echo "Warning: Could not determine shell profile. Please add the following to your shell profile manually:"
    echo "export GDK_BACKEND=wayland"
    echo "export QT_QPA_PLATFORM=wayland"
    echo "export XDG_SESSION_TYPE=wayland"
    echo "export WAYLAND_DISPLAY=$XDG_RUNTIME_DIR/wayland-0"
fi

if [ -n "$SHELL_PROFILE" ] && [ -f "$SHELL_PROFILE" ]; then
    # Check if variables already exist
    if ! grep -q "GDK_BACKEND=wayland" "$SHELL_PROFILE"; then
        echo "export GDK_BACKEND=wayland" >> "$SHELL_PROFILE"
        echo "✓ Added GDK_BACKEND to shell profile"
    fi
    
    if ! grep -q "QT_QPA_PLATFORM=wayland" "$SHELL_PROFILE"; then
        echo "export QT_QPA_PLATFORM=wayland" >> "$SHELL_PROFILE"
        echo "✓ Added QT_QPA_PLATFORM to shell profile"
    fi
    
    if ! grep -q "XDG_SESSION_TYPE=wayland" "$SHELL_PROFILE"; then
        echo "export XDG_SESSION_TYPE=wayland" >> "$SHELL_PROFILE"
        echo "✓ Added XDG_SESSION_TYPE to shell profile"
    fi
    
    if ! grep -q "WAYLAND_DISPLAY=" "$SHELL_PROFILE"; then
        echo "export WAYLAND_DISPLAY=$XDG_RUNTIME_DIR/wayland-0" >> "$SHELL_PROFILE"
        echo "✓ Added WAYLAND_DISPLAY to shell profile"
    fi
fi

# 4. Create a script to restart VS Code with proper Wayland settings
mkdir -p "$HOME/bin"
cat > "$HOME/bin/restart-vscode-wayland.sh" << 'EOF'
#!/bin/bash
# Script to restart VS Code with proper Wayland environment variables

echo "Restarting VS Code with Wayland configuration..."

# Kill any existing VS Code instances
pkill -f "code"

# Start VS Code with proper Wayland settings
export GDK_BACKEND=wayland
export QT_QPA_PLATFORM=wayland
export XDG_SESSION_TYPE=wayland
export WAYLAND_DISPLAY=$XDG_RUNTIME_DIR/wayland-0

# Launch VS Code in the background
code --no-sandbox --disable-gpu &

echo "VS Code restarted with Wayland configuration."
EOF

chmod +x "$HOME/bin/restart-vscode-wayland.sh"

echo "✓ Created restart script: $HOME/bin/restart-vscode-wayland.sh"

# 5. Create a desktop entry for easy access
mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/vscode-wayland.desktop" << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=VS Code - Wayland
Comment=Code Editing. Redefined.
Exec=/home/adminbill/bin/restart-vscode-wayland.sh
Icon=/usr/share/code/icons/icon.png
Categories=Development;IDE;
Terminal=false
StartupNotify=true
MimeType=text/plain;inode/directory;
Keywords=vscode;
Actions=new-window;

[Desktop Action new-window]
Name=New Window
Exec=/home/adminbill/bin/restart-vscode-wayland.sh --new-window
EOF
echo "✓ Created desktop entry: $HOME/.local/share/applications/vscode-wayland.desktop"

# 6. Final instructions
echo ""
echo "=== Configuration Complete ==="
echo ""
echo "1. Restart your computer or log out and back in to ensure Wayland is properly loaded."
echo "2. Launch VS Code using the new 'VS Code - Wayland' application from your applications menu,"
echo "   or run: $HOME/bin/restart-vscode-wayland.sh"
echo "3. In VS Code, open a terminal (Ctrl+\`) and test copy-paste functionality."
echo ""
echo "If you still experience issues:"
echo "- Make sure you're running in Wayland session (not X11)"
echo "- Check if your NVIDIA drivers are properly installed for Wayland support"
echo "- Try changing the default shell profile to zsh if using bash continues to have issues"
echo ""
echo "Your VS Code terminal should now have working copy-paste functionality!"

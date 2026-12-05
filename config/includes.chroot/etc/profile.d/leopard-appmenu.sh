# Leopard Linux application-menu integration.
# GTK_MODULES may already contain other modules, so append rather than replace.
case ":${GTK_MODULES:-}:" in
  *:appmenu-gtk-module:*) ;;
  *) GTK_MODULES="${GTK_MODULES:+$GTK_MODULES:}appmenu-gtk-module" ;;
esac
export GTK_MODULES
export UBUNTU_MENUPROXY=1
export QT_QPA_PLATFORMTHEME=appmenu-qt5

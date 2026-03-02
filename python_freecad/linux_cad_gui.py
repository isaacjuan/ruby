#!/usr/bin/env python3
# ============================================
# Menu GUI completo con FreeCAD + PyQt5
# Requiere: pacman -S freecad python-pyqt5
# ============================================

import sys
import os
import subprocess
from PyQt5.QtWidgets import (QApplication, QWidget, QVBoxLayout, QHBoxLayout,
                             QPushButton, QLabel, QLineEdit, QGroupBox, QComboBox)
from PyQt5.QtCore import Qt, QThread, pyqtSignal

class CADWorker(QThread):
    """Worker thread para ejecutar operaciones CAD sin bloquear la GUI"""
    finished = pyqtSignal(str)
    error = pyqtSignal(str)

    def __init__(self, operation, params):
        super().__init__()
        self.operation = operation
        self.params = params

    def run(self):
        try:
            if self.operation == 'freecad_tetrahedron':
                result = self.run_freecad_tetrahedron()
            elif self.operation == 'openscad_tetrahedron':
                result = self.run_openscad_tetrahedron()
            else:
                result = f"Operación {self.operation} no implementada"

            self.finished.emit(result)
        except Exception as e:
            self.error.emit(str(e))

    def run_freecad_tetrahedron(self):
        """Ejecutar script de FreeCAD"""
        script_path = os.path.join(os.path.dirname(__file__), 'freecad_tetrahedron.py')
        result = subprocess.run(['python3', script_path],
                              capture_output=True, text=True, cwd=os.path.dirname(__file__))
        return "Tetraedro creado en FreeCAD" if result.returncode == 0 else result.stderr

    def run_openscad_tetrahedron(self):
        """Generar y abrir archivo OpenSCAD"""
        script_path = os.path.join(os.path.dirname(__file__), 'openscad_tetrahedron.py')
        result = subprocess.run(['python3', script_path],
                              capture_output=True, text=True, cwd=os.path.dirname(__file__))

        if result.returncode == 0:
            scad_file = os.path.join(os.path.dirname(__file__), 'tetrahedron.scad')
            if os.path.exists(scad_file):
                subprocess.run(['openscad', scad_file])
                return "Archivo OpenSCAD generado y abierto"
            else:
                return "Error: archivo SCAD no encontrado"
        else:
            return result.stderr

class CADMenuApp(QWidget):
    def __init__(self):
        super().__init__()
        self.current_worker = None
        self.initUI()

    def initUI(self):
        self.setWindowTitle('Sólidos CAD - Linux')
        self.setGeometry(300, 300, 400, 500)

        layout = QVBoxLayout()

        # Título
        title = QLabel(':: Sólidos CAD en Linux ::')
        title.setAlignment(Qt.AlignCenter)
        title.setStyleSheet("font-size: 14px; font-weight: bold; margin: 10px;")
        layout.addWidget(title)

        # Selector de backend CAD
        backend_group = QGroupBox("Backend CAD")
        backend_layout = QVBoxLayout()

        self.backend_combo = QComboBox()
        self.backend_combo.addItems([
            "FreeCAD (Recomendado)",
            "OpenSCAD",
            "Wine + AutoCAD (Requiere configuración)"
        ])
        backend_layout.addWidget(self.backend_combo)

        backend_group.setLayout(backend_layout)
        layout.addWidget(backend_group)

        # Parámetros
        params_group = QGroupBox("Parámetros")
        params_layout = QVBoxLayout()

        # Centro
        center_layout = QHBoxLayout()
        center_layout.addWidget(QLabel("Centro (X,Y,Z):"))
        self.center_x = QLineEdit("10")
        self.center_y = QLineEdit("10")
        self.center_z = QLineEdit("0")
        center_layout.addWidget(self.center_x)
        center_layout.addWidget(self.center_y)
        center_layout.addWidget(self.center_z)
        params_layout.addLayout(center_layout)

        # Arista
        edge_layout = QHBoxLayout()
        edge_layout.addWidget(QLabel("Longitud arista:"))
        self.edge_length = QLineEdit("5")
        edge_layout.addWidget(self.edge_length)
        params_layout.addLayout(edge_layout)

        params_group.setLayout(params_layout)
        layout.addWidget(params_group)

        # Botones de sólidos
        solids_group = QGroupBox("Sólidos Disponibles")
        solids_layout = QVBoxLayout()

        solids = [
            ('Tetraedro', 'tetrahedron'),
            ('Octaedro', 'octahedron'),
            ('Icosaedro', 'icosahedron'),
            ('Cubo-Octaedro', 'cuboctahedron'),
            ('Columna Dórica', 'doric_column')
        ]

        for solid_name, solid_key in solids:
            button = QPushButton(f"Crear {solid_name}")
            button.clicked.connect(lambda checked, name=solid_name, key=solid_key: self.create_solid(name, key))
            solids_layout.addWidget(button)

        solids_group.setLayout(solids_layout)
        layout.addWidget(solids_group)

        # Status
        self.status_label = QLabel('Listo. Selecciona un backend y crea un sólido.')
        self.status_label.setAlignment(Qt.AlignCenter)
        self.status_label.setStyleSheet("margin: 10px; padding: 5px; border: 1px solid #ccc;")
        layout.addWidget(self.status_label)

        # Botón de configuración
        config_button = QPushButton("Configurar Backend Seleccionado")
        config_button.clicked.connect(self.configure_backend)
        layout.addWidget(config_button)

        self.setLayout(layout)

    def create_solid(self, solid_name, solid_key):
        if self.current_worker and self.current_worker.isRunning():
            self.status_label.setText("Operación en progreso...")
            return

        backend = self.backend_combo.currentText()

        if "FreeCAD" in backend:
            operation = f"freecad_{solid_key}"
        elif "OpenSCAD" in backend:
            operation = f"openscad_{solid_key}"
        else:
            self.status_label.setText("Backend Wine no implementado aún")
            return

        self.status_label.setText(f"Creando {solid_name} con {backend}...")

        # Obtener parámetros
        params = {
            'center': (float(self.center_x.text()), float(self.center_y.text()), float(self.center_z.text())),
            'edge_length': float(self.edge_length.text())
        }

        # Ejecutar en thread separado
        self.current_worker = CADWorker(operation, params)
        self.current_worker.finished.connect(self.on_operation_finished)
        self.current_worker.error.connect(self.on_operation_error)
        self.current_worker.start()

    def on_operation_finished(self, result):
        self.status_label.setText(f"✓ {result}")
        self.current_worker = None

    def on_operation_error(self, error):
        self.status_label.setText(f"✗ Error: {error}")
        self.current_worker = None

    def configure_backend(self):
        backend = self.backend_combo.currentText()

        if "FreeCAD" in backend:
            self.status_label.setText("Verificando FreeCAD...")
            try:
                result = subprocess.run(['freecad', '--version'],
                                      capture_output=True, text=True, timeout=5)
                if result.returncode == 0:
                    self.status_label.setText("✓ FreeCAD está configurado correctamente")
                else:
                    self.status_label.setText("✗ FreeCAD no responde correctamente")
            except FileNotFoundError:
                self.status_label.setText("✗ FreeCAD no está instalado. Ejecuta: sudo pacman -S freecad")
            except subprocess.TimeoutExpired:
                self.status_label.setText("✓ FreeCAD está instalado (respuesta lenta)")

        elif "OpenSCAD" in backend:
            self.status_label.setText("Verificando OpenSCAD...")
            try:
                result = subprocess.run(['openscad', '--version'],
                                      capture_output=True, text=True, timeout=5)
                if result.returncode == 0:
                    self.status_label.setText("✓ OpenSCAD está configurado correctamente")
                else:
                    self.status_label.setText("✗ OpenSCAD no responde correctamente")
            except FileNotFoundError:
                self.status_label.setText("✗ OpenSCAD no está instalado. Ejecuta: sudo pacman -S openscad python-solidpython")

        else:
            self.status_label.setText("Configuración Wine: ejecuta 'ruby wine_adapter.rb --setup'")

def main():
    app = QApplication(sys.argv)
    ex = CADMenuApp()
    ex.show()
    sys.exit(app.exec_())

if __name__ == '__main__':
    main()
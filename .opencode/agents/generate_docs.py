#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Genera los documentos Informe_Proyecto.docx y Manual_Usuario.docx
en formato APA 7 para el proyecto Mesa de Ayuda.
"""

import os
from docx import Document
from docx.shared import Pt, Cm, RGBColor as RGBColorDocx
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

from pptx import Presentation
from pptx.util import Inches, Pt as PtPptx, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE

from lxml import etree

OUTPUT_DIR = r"C:\Users\Cristobal\Desktop\informe"

PY = "C:\\Users\\Cristobal\\AppData\\Local\\Programs\\Python\\Python314\\python.exe"


# ─── helpers ────────────────────────────────────────────────────────────────

def set_run_font(run, name="Times New Roman", size=12, bold=False, italic=False):
    run.font.name = name
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.italic = italic
    rpr = run._element.get_or_add_rPr()
    rDefault = rpr.makeelement(qn("w:rFonts"), {})
    rDefault.set(qn("w:ascii"), name)
    rDefault.set(qn("w:hAnsi"), name)
    rDefault.set(qn("w:cs"), name)
    rpr.append(rDefault)


def add_heading_apa(doc, text, level=1):
    """Add heading in APA format."""
    h = doc.add_heading(text, level=level)
    return h


def add_paragraph_apa(doc, text, bold=False, italic=False, alignment=None, first_line_indent=True):
    """Add a paragraph in APA format."""
    p = doc.add_paragraph()
    run = p.add_run(text)
    set_run_font(run, bold=bold, italic=italic)
    fmt = p.paragraph_format
    fmt.line_spacing = 2.0
    fmt.space_after = Pt(0)
    fmt.space_before = Pt(0)
    if alignment:
        fmt.alignment = alignment
    if first_line_indent and not alignment:
        fmt.first_line_indent = Cm(1.27)
    else:
        fmt.first_line_indent = Cm(0)
    return p


def add_justified(doc, text):
    return add_paragraph_apa(doc, text, alignment=WD_ALIGN_PARAGRAPH.JUSTIFY)


def add_bullet(doc, text, level=0):
    p = doc.add_paragraph(style="List Bullet")
    p.clear()
    run = p.add_run(text)
    set_run_font(run)
    fmt = p.paragraph_format
    fmt.line_spacing = 2.0
    fmt.space_after = Pt(0)
    fmt.space_before = Pt(0)
    if level > 0:
        fmt.left_indent = Cm(1.27 * (level + 1))
    return p


def setup_document():
    """Create a new document with APA 7 configuration."""
    doc = Document()

    # ── Normal style ──
    style = doc.styles["Normal"]
    font = style.font
    font.name = "Times New Roman"
    font.size = Pt(12)
    rpr = style.element.get_or_add_rPr()
    rDefault = rpr.makeelement(qn("w:rFonts"), {})
    rDefault.set(qn("w:ascii"), "Times New Roman")
    rDefault.set(qn("w:hAnsi"), "Times New Roman")
    rDefault.set(qn("w:cs"), "Times New Roman")
    rpr.append(rDefault)
    pf = style.paragraph_format
    pf.line_spacing = 2.0
    pf.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    pf.first_line_indent = Cm(1.27)
    pf.space_after = Pt(0)
    pf.space_before = Pt(0)

    # ── Margins 1 inch ──
    for section in doc.sections:
        section.top_margin = Cm(2.54)
        section.bottom_margin = Cm(2.54)
        section.left_margin = Cm(2.54)
        section.right_margin = Cm(2.54)

    # ── Heading styles APA ──
    for level in range(1, 5):
        hs = doc.styles[f"Heading {level}"]
        hs.font.name = "Times New Roman"
        hs.font.color.rgb = RGBColorDocx(0, 0, 0)
        hs.font.bold = True
        hs.paragraph_format.line_spacing = 2.0
        hs.paragraph_format.first_line_indent = Cm(0)
        hs.paragraph_format.space_before = Pt(0)
        hs.paragraph_format.space_after = Pt(0)
        if level == 1:
            hs.font.size = Pt(14)
            hs.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
        elif level == 2:
            hs.font.size = Pt(12)
            hs.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.LEFT
        else:
            hs.font.size = Pt(12)
            hs.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.LEFT
            if level == 3:
                hs.font.italic = True

    # ── Remove first-line indent from all headings ──
    for level in range(1, 5):
        hs = doc.styles[f"Heading {level}"]
        hs.paragraph_format.first_line_indent = Cm(0)

    return doc


# ── helpers de tabla ───────────────────────────────────────────────────────

def add_table_apa(doc, headers, rows):
    """Add a table in APA format."""
    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    table.style = 'Table Grid'
    for i, h in enumerate(headers):
        cell = table.rows[0].cells[i]
        cell.text = ''
        run = cell.paragraphs[0].add_run(h)
        set_run_font(run, bold=True, size=10)
        cell.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
    for ri, row in enumerate(rows):
        for ci, val in enumerate(row):
            cell = table.rows[ri + 1].cells[ci]
            cell.text = ''
            run = cell.paragraphs[0].add_run(str(val))
            set_run_font(run, size=10)
            cell.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
    return table


# ═══════════════════════════════════════════════════════════════════════════
# DOCUMENTO 1: INFORME_PROYECTO.DOCX
# ═══════════════════════════════════════════════════════════════════════════

def build_informe():
    doc = setup_document()

    # ── 1. RESUMEN ──
    add_heading_apa(doc, "Resumen", level=1)
    add_justified(doc,
        "El presente documento describe el desarrollo del proyecto \"Mesa de Ayuda\", "
        "una aplicación móvil para la gestión de tickets de soporte técnico desarrollada "
        "con Flutter para el frontend y NestJS para el backend, utilizando PostgreSQL "
        "como sistema gestor de base de datos. La aplicación implementa tres roles de "
        "usuario —administrador, técnico y usuario final— y proporciona funcionalidades "
        "de creación de tickets, asignación por especialidad, notificaciones en tiempo "
        "real mediante Socket.IO, autenticación biométrica y generación de reportes PDF. "
        "El proyecto consta de un backend con 6 módulos y 49 archivos TypeScript, y un "
        "frontend con 71 archivos Dart distribuidos en 17 rutas. Los resultados obtenidos "
        "demuestran una aplicación funcional con 0 errores de análisis en el frontend y "
        "0 errores de compilación en el backend."
    )

    # ── 2. FORMULACIÓN DEL PROBLEMA ──
    add_heading_apa(doc, "Formulación del Problema", level=1)
    add_justified(doc,
        "En muchas organizaciones, el proceso de reporte y atención de incidencias "
        "tecnológicas se realiza mediante canales no estructurados como llamadas "
        "telefónicas, correos electrónicos o mensajería instantánea. Esta falta de "
        "sistematización genera diversos problemas que afectan la eficiencia del "
        "departamento de soporte técnico y la satisfacción de los usuarios."
    )
    add_justified(doc,
        "Entre los principales problemas identificados se encuentran: la pérdida de "
        "tickets de soporte debido a la falta de un registro centralizado, la dificultad "
        "para asignar técnicos de acuerdo a su especialidad y disponibilidad, la "
        "imposibilidad de realizar un seguimiento del estado de las incidencias en "
        "tiempo real, la falta de trazabilidad histórica de las acciones realizadas "
        "sobre cada ticket, y la dificultad para generar reportes estadísticos sobre "
        "el desempeño del área de soporte."
    )
    add_justified(doc,
        "Ante esta situación, se identificó la necesidad de desarrollar una aplicación "
        "móvil que permita a los usuarios reportar incidencias de manera rápida y "
        "estructurada, a los técnicos visualizar y atender los tickets asignados según "
        "su especialidad, y a los administradores gestionar el flujo completo de soporte "
        "con capacidades de monitoreo y generación de reportes."
    )

    # ── 3. OBJETIVO GENERAL ──
    add_heading_apa(doc, "Objetivo General", level=1)
    add_justified(doc,
        "Desarrollar una aplicación móvil para la gestión de tickets de soporte técnico "
        "que permita a los usuarios reportar incidencias y a los técnicos dar seguimiento "
        "en tiempo real, optimizando el proceso de atención de requerimientos informáticos "
        "en la organización."
    )

    # ── 4. OBJETIVOS ESPECÍFICOS ──
    add_heading_apa(doc, "Objetivos Específicos", level=1)
    objetivos = [
        "Implementar un sistema de autenticación segura mediante JWT (JSON Web Tokens) "
        "con soporte para inicio de sesión biométrico.",
        "Desarrollar un módulo de gestión de usuarios que permita el registro, edición "
        "y desactivación de cuentas con asignación de roles y especialidades.",
        "Crear un sistema de gestión de tickets con cambios de estado (Pendiente, En "
        "Progreso, Resuelto) y asignación automática de técnicos por especialidad.",
        "Implementar notificaciones en tiempo real mediante Socket.IO y notificaciones "
        "push con Firebase Cloud Messaging.",
        "Desarrollar un módulo de reportes que permita generar documentos PDF con "
        "filtros por técnico y rango de fechas.",
        "Implementar una interfaz de usuario responsiva con Material Design 3 y soporte "
        "para tema claro y oscuro."
    ]
    for obj in objetivos:
        add_justified(doc, obj)

    # ── 5. MARCO TEÓRICO ──
    add_heading_apa(doc, "Marco Teórico", level=1)

    add_heading_apa(doc, "Tecnologías Utilizadas", level=2)
    add_justified(doc,
        "El proyecto Mesa de Ayuda se desarrolló utilizando un stack tecnológico moderno "
        "basado en JavaScript/TypeScript para el backend y Dart para el frontend. "
        "A continuación se describen las principales tecnologías empleadas."
    )

    add_heading_apa(doc, "Flutter", level=2)
    add_justified(doc,
        "Flutter es un framework de código abierto desarrollado por Google para la "
        "creación de aplicaciones nativas multiplataforma a partir de un único código "
        "base. Utiliza el lenguaje Dart y proporciona un conjunto completo de widgets "
        "personalizables que permiten construir interfaces de usuario modernas y "
        "responsivas. En el proyecto se utilizó Flutter 3.x con Dart ^3.12.0, "
        "empleando Riverpod como gestor de estado, GoRouter para el enrutamiento, "
        "Dio para las peticiones HTTP, y flutter_secure_storage para el almacenamiento "
        "seguro de credenciales. La aplicación consta de 71 archivos Dart distribuidos "
        "en 17 rutas y más de 20 providers."
    )

    add_heading_apa(doc, "NestJS", level=2)
    add_justified(doc,
        "NestJS es un framework progresivo para Node.js que permite construir "
        "aplicaciones del lado del servidor eficientes y escalables. Utiliza TypeScript "
        "y combina elementos de programación orientada a objetos, funcional y reactiva. "
        "En el proyecto se utilizó NestJS versión 11 con TypeORM como ORM para la "
        "gestión de la base de datos PostgreSQL. El backend está estructurado en 6 "
        "módulos (Auth, Usuarios, Tickets, Categorías, Notificaciones y Seed) con "
        "49 archivos TypeScript. La autenticación se implementó con Passport.js y "
        "JWT, y las notificaciones en tiempo real con Socket.IO."
    )

    add_heading_apa(doc, "Base de Datos", level=2)
    add_justified(doc,
        "PostgreSQL es un sistema de gestión de bases de datos relacional de código "
        "abierto, reconocido por su robustez, extensibilidad y cumplimiento de "
        "estándares SQL. En el proyecto se utilizó PostgreSQL 16 como motor de base "
        "de datos, con TypeORM como ORM para la sincronización automática del esquema "
        "(synchronize: true). La base de datos denominada \"mesa_ayuda\" está compuesta "
        "por 11 tablas: roles, especialidades, usuarios, estados_ticket, prioridades, "
        "categorias, tipos_problema, tickets, historial_tickets, notificaciones y "
        "device_tokens. Las contraseñas se almacenan cifradas mediante bcrypt."
    )

    add_heading_apa(doc, "API REST", level=2)
    add_justified(doc,
        "La arquitectura del sistema se basa en una API RESTful que expone 13 endpoints "
        "operativos para la comunicación entre el frontend y el backend. Los endpoints "
        "cubren las operaciones de autenticación (POST /auth/login), gestión de usuarios "
        "(GET/POST /usuarios, PUT/DELETE /usuarios/:id), gestión de tickets "
        "(POST /tickets, GET /tickets, GET /tickets/urgentes, GET /tickets/:id, "
        "PUT /tickets/:id/estado), y notificaciones (GET /notificaciones, "
        "PUT /notificaciones/:id/leer). Todos los endpoints protegidos requieren "
        "autenticación JWT y, cuando corresponde, autorización por roles mediante "
        "RolesGuard."
    )

    # ── 6. MARCO APLICATIVO ──
    add_heading_apa(doc, "Marco Aplicativo", level=1)
    add_justified(doc,
        "El proyecto Mesa de Ayuda se desarrolló siguiendo una arquitectura "
        "cliente-servidor de tres capas. La capa de presentación está implementada "
        "en Flutter y se comunica con la capa de negocio a través de una API RESTful. "
        "La capa de negocio está desarrollada con NestJS y se conecta a la capa de "
        "datos representada por PostgreSQL."
    )
    add_justified(doc,
        "La comunicación en tiempo real se maneja mediante Socket.IO, estableciendo un "
        "canal bidireccional entre el frontend y el backend para la transmisión "
        "instantánea de notificaciones de nuevos tickets y actualizaciones de estado. "
        "El frontend implementa el patrón Provider (Riverpod) para la gestión del estado, "
        "GoRouter para el enrutamiento declarativo con protección de rutas basada en "
        "autenticación y roles, y Dio como cliente HTTP con interceptores para la "
        "gestión automática del token JWT."
    )
    add_justified(doc,
        "El backend está estructurado en 6 módulos: Auth (autenticación JWT), Usuarios "
        "(CRUD de usuarios), Tickets (gestión de tickets con cambios de estado), "
        "Categorías (categorías y tipos de problema), Notificaciones (Socket.IO + FCM) "
        "y Seed (carga inicial de datos maestros)."
    )
    add_justified(doc,
        "El frontend consta de 17 rutas distribuidas en pantallas para cada rol: "
        "inicio de sesión, panel de usuario (crear ticket, mis tickets), panel de "
        "técnico (dashboard con KPIs, lista de tickets), panel de administrador "
        "(dashboard, gestión de usuarios/técnicos, tickets, reportes), detalle de "
        "ticket, notificaciones y ajustes."
    )

    add_heading_apa(doc, "Metodología", level=2)
    add_justified(doc,
        "El desarrollo del proyecto se realizó bajo un enfoque ágil, dividiendo el "
        "trabajo en iteraciones o sprints con entregas incrementales. Cada sprint "
        "abarcó un conjunto de funcionalidades específicas, desde la configuración "
        "inicial del entorno hasta la implementación completa de los módulos."
    )
    add_justified(doc,
        "Las etapas del desarrollo incluyeron: planificación y diseño de la "
        "arquitectura, configuración del backend con NestJS y PostgreSQL, desarrollo "
        "del frontend con Flutter, integración de módulos (Socket.IO, JWT, FCM), "
        "pruebas de funcionalidad y corrección de errores, y generación de "
        "documentación técnica y manual de usuario."
    )

    # ── 7. CRONOGRAMA ──
    add_heading_apa(doc, "Cronograma", level=1)
    add_justified(doc,
        "El proyecto se desarrolló a lo largo de aproximadamente 10 semanas, "
        "distribuidas en las siguientes fases:"
    )

    add_table_apa(doc,
        ["Fase", "Actividades", "Duración"],
        [
            ["1. Planificación", "Definición de requisitos, diseño de BD, arquitectura", "1 semana"],
            ["2. Backend", "Configuración NestJS, módulos Auth y Usuarios", "2 semanas"],
            ["3. Backend", "Módulos Tickets, Categorías, Notificaciones, Seed", "2 semanas"],
            ["4. Frontend", "Configuración Flutter, login, pantalla usuario", "2 semanas"],
            ["5. Frontend", "Pantallas técnico, admin, detalle ticket, reportes", "2 semanas"],
            ["6. Integración", "Socket.IO, notificaciones, pruebas de flujo", "1 semana"],
        ],
    )

    add_paragraph_apa(doc, "", first_line_indent=False)
    add_justified(doc,
        "El cronograma presentado es una estimación basada en el desarrollo real "
        "del proyecto. Las fases pueden haberse superpuesto o ajustado según las "
        "necesidades del desarrollo."
    )

    # ── 8. CONCLUSIONES ──
    add_heading_apa(doc, "Conclusiones", level=1)
    add_justified(doc,
        "El desarrollo del proyecto Mesa de Ayuda demostró que la combinación de "
        "Flutter para el frontend y NestJS para el backend constituye una solución "
        "sólida y eficiente para aplicaciones empresariales de gestión de soporte "
        "técnico. La arquitectura cliente-servidor con comunicación REST y tiempo "
        "real mediante Socket.IO proporciona una experiencia de usuario fluida y "
        "actualizaciones instantáneas."
    )
    add_justified(doc,
        "La implementación de roles de usuario (administrador, técnico y usuario "
        "final) permitió diseñar interfaces y funcionalidades específicas para cada "
        "perfil, optimizando el flujo de trabajo de soporte técnico. El sistema de "
        "notificaciones en tiempo real garantiza que los técnicos reciban alertas "
        "inmediatas sobre nuevos tickets de su especialidad."
    )
    add_justified(doc,
        "La elección de PostgreSQL como base de datos relacional, junto con TypeORM "
        "para la gestión del esquema, proporcionó una capa de persistencia robusta "
        "y fácil de mantener. Las 11 tablas diseñadas cubren completamente el dominio "
        "del problema, permitiendo la trazabilidad completa de cada ticket desde su "
        "creación hasta su resolución."
    )

    # ── 9. BIBLIOGRAFÍA Y WEBGRAFÍA ──
    add_heading_apa(doc, "Bibliografía y Webgrafía", level=1)
    refs = [
        "Google. (2024). Flutter documentation. https://docs.flutter.dev/",
        "NestJS. (2024). NestJS - A progressive Node.js framework. https://docs.nestjs.com/",
        "TypeORM. (2024). TypeORM documentation. https://typeorm.io/",
        "PostgreSQL Global Development Group. (2024). PostgreSQL documentation. "
        "https://www.postgresql.org/docs/",
        "Dart. (2024). Dart programming language. https://dart.dev/",
        "Riverpod. (2024). Riverpod - A reactive caching and data-binding framework. "
        "https://riverpod.dev/",
        "Socket.IO. (2024). Socket.IO documentation. https://socket.io/docs/",
    ]
    for ref in refs:
        p = doc.add_paragraph()
        run = p.add_run(ref)
        set_run_font(run)
        fmt = p.paragraph_format
        fmt.line_spacing = 2.0
        fmt.space_after = Pt(0)
        fmt.space_before = Pt(0)
        fmt.first_line_indent = Cm(0)
        fmt.left_indent = Cm(1.27)
        fmt.first_line_indent = Cm(-1.27)

    # ── 10. ANEXOS ──
    doc.add_page_break()
    add_heading_apa(doc, "Anexos", level=1)
    add_justified(doc,
        "Los anexos de este informe incluyen las capturas de pantalla de la aplicación "
        "en funcionamiento, mostrando las principales interfaces y funcionalidades "
        "del sistema Mesa de Ayuda."
    )
    add_paragraph_apa(doc, "", first_line_indent=False)

    # Save
    path = os.path.join(OUTPUT_DIR, "Informe_Proyecto.docx")
    doc.save(path)
    return path


# ═══════════════════════════════════════════════════════════════════════════
# DOCUMENTO 2: MANUAL_USUARIO.DOCX
# ═══════════════════════════════════════════════════════════════════════════

def build_manual():
    doc = setup_document()

    # ── 1. INTRODUCCIÓN ──
    add_heading_apa(doc, "Introducción", level=1)
    add_justified(doc,
        "Mesa de Ayuda es una aplicación móvil diseñada para la gestión de tickets "
        "de soporte técnico. Permite a los usuarios reportar incidencias informáticas, "
        "a los técnicos dar seguimiento y resolver los tickets asignados, y a los "
        "administradores gestionar todo el flujo de trabajo de soporte."
    )
    add_justified(doc,
        "Este manual describe paso a paso las funcionalidades disponibles para cada "
        "rol de usuario, desde el inicio de sesión hasta el cierre de sesión, "
        "incluyendo la creación y seguimiento de tickets, la gestión de usuarios "
        "y la generación de reportes."
    )

    # ── 2. INICIO DE SESIÓN ──
    add_heading_apa(doc, "Inicio de Sesión", level=1)
    add_justified(doc,
        "Al abrir la aplicación, se presenta la pantalla de inicio de sesión. "
        "Ingrese su correo electrónico y contraseña proporcionados por el "
        "administrador del sistema. Presione el botón \"Iniciar Sesión\" para "
        "acceder a la aplicación."
    )
    add_justified(doc,
        "Si es la primera vez que inicia sesión y su dispositivo cuenta con "
        "autenticación biométrica (huella digital), la aplicación le ofrecerá "
        "habilitar esta opción para acceder más rápidamente en el futuro. "
        "Si ya tiene la biometría habilitada, al abrir la aplicación se "
        "solicitará automáticamente su huella digital."
    )
    add_justified(doc,
        "En la pantalla de inicio de sesión también encontrará un botón con "
        "ícono de huella digital que le permite acceder mediante biometría "
        "si ya la configuró previamente."
    )

    # ── 3. PANEL DE USUARIO ──
    add_heading_apa(doc, "Panel de Usuario", level=1)
    add_justified(doc,
        "Al iniciar sesión como usuario, accederá al panel principal donde "
        "encontrará las categorías de problemas disponibles: Sistemas, "
        "Mantenimiento de PCs e Internet. Desde aquí puede crear un nuevo "
        "ticket o acceder a sus tickets existentes."
    )

    add_heading_apa(doc, "Crear un Ticket", level=2)
    add_justified(doc,
        "Para crear un nuevo ticket, seleccione la categoría del problema "
        "(Sistemas, Mantenimiento de PCs o Internet). Luego seleccione el "
        "tipo de problema específico dentro de esa categoría. Por ejemplo, "
        "dentro de Sistemas puede seleccionar: \"No puedo iniciar sesión en "
        "mi equipo\", \"El sistema operativo no arranca\", entre otros."
    )
    add_justified(doc,
        "A continuación, seleccione el nivel de urgencia: Normal o Urgente. "
        "Si el problema requiere atención inmediata, seleccione Urgente. "
        "Finalmente, escriba una descripción detallada del problema en el "
        "campo de texto y presione \"Crear Ticket\"."
    )

    add_heading_apa(doc, "Mis Tickets", level=2)
    add_justified(doc,
        "En la sección \"Mis Tickets\" puede ver todos los tickets que ha "
        "creado, ordenados por fecha. Cada ticket muestra su estado actual "
        "(Pendiente, En Progreso o Resuelto), la categoría y el nivel de "
        "urgencia. Los tickets urgentes se muestran con una etiqueta roja "
        "y un ícono de alerta."
    )
    add_justified(doc,
        "Al seleccionar un ticket, puede ver el detalle completo incluyendo "
        "la descripción, el técnico asignado (si aplica), el historial de "
        "cambios de estado y el tiempo transcurrido desde la creación. "
        "El detalle se actualiza en tiempo real cuando el técnico cambia "
        "el estado del ticket."
    )

    # ── 4. PANEL DE TÉCNICO ──
    add_heading_apa(doc, "Panel de Técnico", level=1)
    add_justified(doc,
        "Al iniciar sesión como técnico, accederá a un dashboard que muestra "
        "indicadores clave de su desempeño: tickets pendientes, en progreso, "
        "resueltos, urgentes, asignados a usted y atendidos en total."
    )

    add_heading_apa(doc, "Lista de Tickets", level=2)
    add_justified(doc,
        "Desde el menú lateral puede acceder a la lista completa de tickets. "
        "Aquí verá los tickets asignados a usted y los tickets sin asignar "
        "de su especialidad. Puede filtrar los tickets por estado: todos, "
        "pendientes, en progreso o resueltos."
    )

    add_heading_apa(doc, "Cambiar Estado de un Ticket", level=2)
    add_justified(doc,
        "Para atender un ticket, selecciónelo de la lista. En la pantalla "
        "de detalle, puede cambiar su estado siguiendo esta secuencia:"
    )
    add_justified(doc,
        "1. De Pendiente a En Progreso: indica que está trabajando en el "
        "ticket. Al hacer este cambio, el ticket se asigna automáticamente "
        "a usted."
    )
    add_justified(doc,
        "2. De En Progreso a Resuelto: indica que el problema ha sido "
        "solucionado. Opcionalmente puede agregar un comentario explicando "
        "la solución."
    )
    add_justified(doc,
        "3. De En Progreso a Pendiente: si necesita más información del "
        "usuario, puede devolver el ticket a Pendiente."
    )

    # ── 5. PANEL DE ADMINISTRADOR ──
    add_heading_apa(doc, "Panel de Administrador", level=1)
    add_justified(doc,
        "Al iniciar sesión como administrador, accederá a un dashboard con "
        "indicadores globales del sistema: total de tickets, tickets por "
        "estado, tickets urgentes, total de usuarios, usuarios activos y "
        "técnicos registrados."
    )

    add_heading_apa(doc, "Gestión de Usuarios", level=2)
    add_justified(doc,
        "Desde el menú lateral, seleccione \"Usuarios\" para ver la lista "
        "de usuarios registrados. Puede filtrar por rol y buscar por nombre. "
        "Para crear un nuevo usuario, presione el botón \"+\" y complete "
        "el formulario con: nombres, correo electrónico, contraseña, cargo, "
        "piso, oficina, rol y especialidad (solo para técnicos)."
    )
    add_justified(doc,
        "Para editar un usuario, selecciónelo de la lista y modifique los "
        "campos necesarios. Para desactivar un usuario, utilice la opción "
        "correspondiente en su perfil."
    )

    add_heading_apa(doc, "Gestión de Técnicos", level=2)
    add_justified(doc,
        "En la sección \"Técnicos\" puede ver todos los técnicos registrados "
        "y filtrarlos por especialidad: Sistemas, Mantenimiento de "
        "Computadoras o Internet. También puede ver todos los usuarios "
        "incluyendo administradores."
    )

    add_heading_apa(doc, "Reportes PDF", level=2)
    add_justified(doc,
        "En la sección \"Reportes\" puede generar documentos PDF con el "
        "listado de tickets atendidos. Seleccione un técnico específico "
        "o deje la opción \"Todos los técnicos\" para incluir a todos. "
        "Seleccione una fecha de inicio y una fecha de fin para filtrar "
        "por rango de fechas. Presione \"Generar Reporte\" para previsualizar "
        "el documento y luego descargarlo o imprimirlo."
    )

    # ── 6. NOTIFICACIONES ──
    add_heading_apa(doc, "Notificaciones", level=1)
    add_justified(doc,
        "La aplicación cuenta con un sistema de notificaciones en tiempo "
        "real. Cuando se crea un nuevo ticket, los administradores y los "
        "técnicos de la especialidad correspondiente reciben una notificación "
        "instantánea. Cuando se actualiza el estado de un ticket, el usuario "
        "que creó el ticket recibe una notificación."
    )
    add_justified(doc,
        "Para ver sus notificaciones, presione el ícono de campana en la "
        "barra superior. Las notificaciones no leídas se muestran resaltadas. "
        "Presione una notificación para ir al detalle del ticket relacionado. "
        "Puede marcar las notificaciones como leídas presionando el ícono "
        "correspondiente."
    )
    add_justified(doc,
        "Si la aplicación está en segundo plano, las notificaciones push "
        "se mostrarán en la barra de notificaciones del dispositivo."
    )

    # ── 7. AJUSTES ──
    add_heading_apa(doc, "Ajustes", level=1)
    add_justified(doc,
        "En la pantalla de ajustes puede personalizar su experiencia de "
        "usuario. Las opciones disponibles son:"
    )
    add_justified(doc,
        "Tema de la aplicación: puede seleccionar entre tema Claro, Oscuro "
        "o Seguir el tema del sistema. El tema claro utiliza una paleta de "
        "colores azul sobre fondo blanco, mientras que el tema oscuro "
        "utiliza azul marino con acentos neón."
    )
    add_justified(doc,
        "Autenticación biométrica: puede habilitar o deshabilitar el inicio "
        "de sesión mediante huella digital. Al habilitar esta opción, el "
        "sistema verificará que su dispositivo sea compatible con la "
        "autenticación biométrica."
    )

    # ── 8. CIERRE DE SESIÓN ──
    add_heading_apa(doc, "Cierre de Sesión", level=1)
    add_justified(doc,
        "Para cerrar sesión, abra el menú lateral presionando el ícono de "
        "tres líneas en la esquina superior izquierda. Seleccione la opción "
        "\"Cerrar Sesión\" al final del menú. La aplicación lo redirigirá "
        "a la pantalla de inicio de sesión."
    )
    add_justified(doc,
        "Si tiene habilitada la autenticación biométrica, al cerrar sesión "
        "podrá volver a ingresar usando su huella digital sin necesidad "
        "de ingresar credenciales manualmente."
    )

    # Save
    path = os.path.join(OUTPUT_DIR, "Manual_Usuario.docx")
    doc.save(path)
    return path


# ═══════════════════════════════════════════════════════════════════════════
# DOCUMENTO 3: PROYECTO_DE_PASANTIA.DOCX
# ═══════════════════════════════════════════════════════════════════════════

def build_pasantia():
    doc = setup_document()

    # ── PORTADA ──
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(72)
    p.paragraph_format.first_line_indent = Cm(0)
    run = p.add_run("PROYECTO DE PASANTÍA")
    set_run_font(run, size=16, bold=True)
    p.paragraph_format.line_spacing = 2.0

    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.first_line_indent = Cm(0)
    run = p.add_run(
        "Mesa de Ayuda — Sistema de Gestión de Tickets de Soporte Técnico"
    )
    set_run_font(run, size=14, bold=True)
    p.paragraph_format.line_spacing = 2.0

    for _ in range(4):
        doc.add_paragraph("")

    portada_data = [
        ("Estudiante:", "Cristobal Ticona Quispe"),
        ("Orientador de Pasantía:", "Ing. Walter Paco Siles"),
        ("Lugar de realización:", "POSGRADO"),
    ]
    for label, value in portada_data:
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        p.paragraph_format.first_line_indent = Cm(0)
        p.paragraph_format.left_indent = Cm(3)
        run = p.add_run(f"{label} ")
        set_run_font(run, bold=True)
        run = p.add_run(value)
        set_run_font(run)
        p.paragraph_format.line_spacing = 2.0

    doc.add_page_break()

    # ── RESUMEN ──
    add_heading_apa(doc, "Resumen", level=1)
    add_justified(doc,
        "El presente proyecto describe el desarrollo de \"Mesa de Ayuda\", una "
        "aplicación móvil para la gestión de tickets de soporte técnico. En la "
        "actualidad, muchas organizaciones enfrentan dificultades en el registro y "
        "seguimiento de incidencias tecnológicas debido a la falta de un sistema "
        "centralizado, lo que genera pérdida de información y demoras en la atención. "
        "El objetivo general del proyecto fue desarrollar una aplicación móvil que "
        "permita a los usuarios reportar incidencias y a los técnicos dar seguimiento "
        "en tiempo real. La metodología empleada fue de tipo ágil, dividiendo el "
        "desarrollo en fases de planificación, construcción del backend con NestJS y "
        "PostgreSQL, desarrollo del frontend con Flutter, e integración de módulos. "
        "Como resultado se obtuvo una aplicación funcional con tres roles de usuario "
        "(administrador, técnico y usuario final), notificaciones en tiempo real "
        "mediante Socket.IO, autenticación biométrica y generación de reportes PDF. "
        "El backend consta de 6 módulos con 49 archivos TypeScript, mientras que el "
        "frontend cuenta con 71 archivos Dart distribuidos en 17 rutas. Se concluye "
        "que la aplicación cumple con los objetivos planteados, proporcionando una "
        "herramienta eficiente para la gestión de soporte técnico."
    )

    # ── 1. FORMULACIÓN DEL PROBLEMA ──
    add_heading_apa(doc, "Formulación del Problema", level=1)
    add_justified(doc,
        "En muchas organizaciones, el proceso de reporte y atención de incidencias "
        "tecnológicas se realiza mediante canales no estructurados como llamadas "
        "telefónicas, correos electrónicos o mensajería instantánea. Esta falta de "
        "sistematización genera pérdida de tickets de soporte, dificultad para asignar "
        "técnicos según su especialidad, imposibilidad de realizar seguimiento en "
        "tiempo real y falta de trazabilidad histórica de las acciones realizadas."
    )
    add_justified(doc,
        "Ante esta situación, surge la necesidad de desarrollar un sistema de "
        "información que permita administrar de manera eficiente los casos de soporte "
        "técnico. En este contexto, la pregunta que guía el presente proyecto es: "
        "¿cómo apoyar en la administración del soporte técnico institucional mediante "
        "un sistema de información para la gestión de tickets que optimice los procesos "
        "de reporte, asignación y seguimiento de incidencias?"
    )

    # ── 2. OBJETIVO GENERAL ──
    add_heading_apa(doc, "Objetivo General", level=1)
    add_justified(doc,
        "Desarrollar una aplicación móvil para la gestión de tickets de soporte "
        "técnico que permita a los usuarios reportar incidencias y a los técnicos "
        "dar seguimiento en tiempo real, optimizando el proceso de atención de "
        "requerimientos informáticos en la organización."
    )

    # ── 2.1 – 2.4 OBJETIVOS ESPECÍFICOS ──
    add_heading_apa(doc, "Objetivos Específicos", level=1)
    objetivos = [
        "Analizar los procesos actuales de reporte y atención de incidencias "
        "técnicas para identificar los requerimientos funcionales y no funcionales "
        "del sistema.",
        "Diseñar la arquitectura del sistema, incluyendo el modelo de base de "
        "datos, los módulos del backend y la estructura de navegación del frontend.",
        "Implementar los módulos de autenticación, gestión de usuarios, gestión "
        "de tickets y notificaciones en tiempo real utilizando NestJS y Flutter.",
        "Evaluar el funcionamiento del sistema mediante pruebas de análisis estático "
        "(flutter analyze) y compilación (npm run build), verificando que no existan "
        "errores ni advertencias."
    ]
    for i, obj in enumerate(objetivos, 1):
        p = doc.add_paragraph()
        run = p.add_run(f"{i}. {obj}")
        set_run_font(run)
        fmt = p.paragraph_format
        fmt.line_spacing = 2.0
        fmt.space_after = Pt(0)
        fmt.space_before = Pt(0)
        fmt.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        fmt.first_line_indent = Cm(1.27)

    # ── 3. MARCO TEÓRICO ──
    add_heading_apa(doc, "Marco Teórico", level=1)
    add_justified(doc,
        "El proyecto Mesa de Ayuda se sustenta en las siguientes tecnologías y "
        "conceptos fundamentales para el desarrollo de aplicaciones móviles "
        "modernas."
    )
    add_justified(doc,
        "Flutter es un framework de código abierto desarrollado por Google para la "
        "creación de aplicaciones nativas multiplataforma a partir de un único código "
        "base. Utiliza el lenguaje Dart y proporciona widgets personalizables para "
        "construir interfaces de usuario modernas (Google, 2024). En el proyecto se "
        "utilizó Flutter 3.x con Dart ^3.12.0, Riverpod como gestor de estado, "
        "GoRouter para enrutamiento y Dio para peticiones HTTP."
    )
    add_justified(doc,
        "NestJS es un framework progresivo para Node.js que permite construir "
        "aplicaciones del lado del servidor eficientes y escalables utilizando "
        "TypeScript (NestJS, 2024). Se utilizó NestJS versión 11 con TypeORM como "
        "ORM para la gestión de la base de datos PostgreSQL, Passport.js con JWT "
        "para autenticación y Socket.IO para notificaciones en tiempo real."
    )
    add_justified(doc,
        "PostgreSQL es un sistema de gestión de bases de datos relacional de código "
        "abierto reconocido por su robustez (PostgreSQL, 2024). La base de datos "
        "\"mesa_ayuda\" está compuesta por 11 tablas: roles, especialidades, usuarios, "
        "estados_ticket, prioridades, categorias, tipos_problema, tickets, "
        "historial_tickets, notificaciones y device_tokens."
    )
    add_justified(doc,
        "La API REST expone 13 endpoints operativos que cubren autenticación "
        "(POST /auth/login), gestión de usuarios (CRUD), gestión de tickets "
        "(creación, listado, cambio de estado) y notificaciones. La seguridad "
        "se implementa mediante JWT con bcrypt para el cifrado de contraseñas "
        "y guards de autorización por roles (Dart, 2024; Riverpod, 2024; "
        "Socket.IO, 2024)."
    )

    # ── 4. MARCO APLICATIVO ──
    add_heading_apa(doc, "Marco Aplicativo", level=1)
    add_justified(doc,
        "El proyecto Mesa de Ayuda se desarrolló siguiendo una arquitectura "
        "cliente-servidor de tres capas: presentación (Flutter), negocio "
        "(NestJS) y datos (PostgreSQL). La comunicación entre frontend y "
        "backend se realiza mediante una API RESTful, mientras que las "
        "notificaciones en tiempo real se manejan a través de Socket.IO."
    )
    add_justified(doc,
        "El backend está estructurado en 6 módulos: Auth (autenticación JWT), "
        "Usuarios (CRUD de usuarios), Tickets (gestión de tickets con cambios "
        "de estado: Pendiente → En Progreso → Resuelto), Categorías (categorías "
        "y tipos de problema), Notificaciones (Socket.IO + FCM) y Seed (carga "
        "inicial de datos maestros con 25 tipos de problema)."
    )
    add_justified(doc,
        "El frontend consta de 71 archivos Dart, 17 rutas y más de 20 providers "
        "con Riverpod. Las pantallas se distribuyen por rol: inicio de sesión, "
        "panel de usuario (crear ticket, mis tickets), panel de técnico "
        "(dashboard con KPIs, lista de tickets por especialidad), panel de "
        "administrador (dashboard global, gestión de usuarios/técnicos, tickets, "
        "reportes PDF), detalle de ticket, notificaciones y ajustes."
    )

    add_heading_apa(doc, "Metodología", level=2)
    add_justified(doc,
        "El desarrollo se realizó bajo un enfoque ágil, dividiendo el trabajo "
        "en fases con entregas incrementales. Cada fase se vincula directamente "
        "con los objetivos específicos planteados:"
    )
    fases_meto = [
        "Fase de análisis (OE1): revisión de procesos actuales, identificación "
        "de requerimientos funcionales y no funcionales.",
        "Fase de diseño (OE2): definición de la arquitectura, modelo de base "
        "de datos de 11 tablas, diseño de la interfaz de usuario.",
        "Fase de implementación (OE3): desarrollo del backend con NestJS (6 "
        "módulos, 49 archivos .ts) y frontend con Flutter (71 archivos .dart).",
        "Fase de evaluación (OE4): pruebas de análisis estático con flutter "
        "analyze (0 errores) y compilación con npm run build (0 errores).",
    ]
    for fase in fases_meto:
        add_bullet(doc, fase, level=0)

    # ── 5. CRONOGRAMA ──
    add_heading_apa(doc, "Cronograma", level=1)
    add_justified(doc,
        "Las actividades del proyecto se organizaron en función del tiempo "
        "de pasantía, distribuidas en los meses de julio, agosto y septiembre "
        "de la siguiente manera:"
    )

    add_table_apa(doc,
        ["Actividades", "Julio", "Agosto", "Septiembre"],
        [
            ["Recolección de la información", "X", "", ""],
            ["Armado de la base de datos", "X", "", ""],
            ["Desarrollo del sistema", "", "X", ""],
            ["Pruebas", "", "", "X"],
            ["Implementación", "", "", "X"],
        ],
    )

    add_paragraph_apa(doc, "", first_line_indent=False)
    add_justified(doc,
        "La evaluación del proyecto se realizará considerando que la institución "
        "otorga el 60% de la nota final mediante un formulario de evaluación, "
        "mientras que el 40% restante corresponde al desenvolvimiento del perfil "
        "profesional, defensa del proyecto y relaciones humanas, evaluado por "
        "la docente a cargo."
    )

    # ── 6. CONCLUSIÓN ──
    add_heading_apa(doc, "Conclusión", level=1)
    add_justified(doc,
        "El desarrollo de Mesa de Ayuda demostró que es posible implementar "
        "una solución móvil integral para la gestión de tickets de soporte "
        "técnico utilizando tecnologías modernas como Flutter y NestJS. La "
        "combinación de estas tecnologías permitió construir una aplicación "
        "funcional con 0 errores de análisis en el frontend y 0 errores de "
        "compilación en el backend."
    )
    add_justified(doc,
        "En cuanto al objetivo general, se logró desarrollar una aplicación "
        "que permite a los usuarios reportar incidencias y a los técnicos dar "
        "seguimiento en tiempo real. Los objetivos específicos se cumplieron "
        "satisfactoriamente: se analizaron los procesos actuales, se diseñó "
        "una arquitectura cliente-servidor con 11 tablas en la base de datos, "
        "se implementaron los módulos de autenticación (JWT + bcrypt + "
        "biométrico), gestión de usuarios (3 roles), gestión de tickets "
        "(3 estados) y notificaciones en tiempo real (Socket.IO), y se "
        "evaluó el sistema obteniendo resultados óptimos en las pruebas."
    )

    # ── BIBLIOGRAFÍA-WEBGRAFÍA ──
    add_heading_apa(doc, "Bibliografía y Webgrafía", level=1)
    refs = [
        "Dart. (2024). Dart programming language. https://dart.dev/",
        "Google. (2024). Flutter documentation. https://docs.flutter.dev/",
        "NestJS. (2024). NestJS - A progressive Node.js framework. "
        "https://docs.nestjs.com/",
        "PostgreSQL Global Development Group. (2024). PostgreSQL documentation. "
        "https://www.postgresql.org/docs/",
        "Riverpod. (2024). Riverpod - A reactive caching and data-binding framework. "
        "https://riverpod.dev/",
        "Socket.IO. (2024). Socket.IO documentation. https://socket.io/docs/",
        "TypeORM. (2024). TypeORM documentation. https://typeorm.io/",
    ]
    for ref in refs:
        p = doc.add_paragraph()
        run = p.add_run(ref)
        set_run_font(run)
        fmt = p.paragraph_format
        fmt.line_spacing = 2.0
        fmt.space_after = Pt(0)
        fmt.space_before = Pt(0)
        fmt.first_line_indent = Cm(0)
        fmt.left_indent = Cm(1.27)
        fmt.first_line_indent = Cm(-1.27)

    # ── ANEXOS ──
    doc.add_page_break()
    add_heading_apa(doc, "Anexos", level=1)
    add_justified(doc,
        "Los anexos de este proyecto incluyen la experiencia adquirida durante "
        "el proceso de la práctica profesional, incluyendo capturas de pantalla "
        "de la aplicación en funcionamiento y las principales interfaces "
        "desarrolladas para cada rol de usuario."
    )
    add_paragraph_apa(doc, "", first_line_indent=False)

    # ── FIRMAS ──
    doc.add_page_break()
    add_heading_apa(doc, "Firmas", level=1)

    p = doc.add_paragraph("")
    p.paragraph_format.first_line_indent = Cm(0)

    firmas = [
        ("Estudiante", "Cristobal Ticona Quispe"),
        ("Supervisor", "Ing. Walter Paco Siles"),
        ("Inmediato Superior", "Ing. Walter Paco Siles"),
    ]
    for label, nombre in firmas:
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.first_line_indent = Cm(0)
        p.paragraph_format.space_before = Pt(48)
        run = p.add_run("_" * 40)
        set_run_font(run)
        p.paragraph_format.line_spacing = 2.0

        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.first_line_indent = Cm(0)
        run = p.add_run(f"{label}")
        set_run_font(run, bold=True)
        p.paragraph_format.line_spacing = 2.0

        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.first_line_indent = Cm(0)
        run = p.add_run(nombre)
        set_run_font(run)
        p.paragraph_format.line_spacing = 2.0

    path = os.path.join(OUTPUT_DIR, "Proyecto_de_Pasantia.docx")
    doc.save(path)
    return path


# ═══════════════════════════════════════════════════════════════════════════
# DOCUMENTO 4: PRESENTACION_DEFENSA.PPTX
# ═══════════════════════════════════════════════════════════════════════════

# ── helpers pptx ────────────────────────────────────────────────────────

BLUE_DARK = RGBColor(0x0D, 0x1B, 0x2A)
BLUE_MAIN = RGBColor(0x15, 0x65, 0xC0)
GOLD = RGBColor(0xFF, 0xD7, 0x00)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
TEXT_DARK = RGBColor(0x33, 0x33, 0x33)
GREEN = RGBColor(0x2E, 0x7D, 0x32)
LIGHT_BLUE_BG = RGBColor(0xE3, 0xF2, 0xFD)


def _add_bg(slide, color):
    """Set solid background color for a slide."""
    background = slide.background
    fill = background.fill
    fill.solid()
    fill.fore_color.rgb = color


def _add_rect(slide, left, top, width, height, color, opacity=None):
    """Add a colored rectangle shape."""
    shape = slide.shapes.add_shape(
        MSO_SHAPE.RECTANGLE, left, top, width, height
    )
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    return shape


def _add_circle(slide, left, top, size, color):
    """Add a colored circle shape."""
    shape = slide.shapes.add_shape(
        MSO_SHAPE.OVAL, left, top, size, size
    )
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    return shape


def _add_line(slide, left, top, width, color, line_width=PtPptx(2)):
    """Add a horizontal line."""
    shape = slide.shapes.add_shape(
        MSO_SHAPE.RECTANGLE, left, top, width, Inches(0.04)
    )
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    return shape


def _add_txt(slide, left, top, width, height, text, size=18, bold=False,
             color=TEXT_DARK, alignment=PP_ALIGN.LEFT, italic=False):
    """Add a text box with formatted text."""
    txBox = slide.shapes.add_textbox(left, top, width, height)
    tf = txBox.text_frame
    tf.word_wrap = True
    p = tf.paragraphs[0]
    p.text = text
    p.font.size = PtPptx(size)
    p.font.bold = bold
    p.font.color.rgb = color
    p.font.italic = italic
    p.alignment = alignment
    return txBox


def _add_multi_txt(slide, left, top, width, height, lines, size=18,
                   color=TEXT_DARK, alignment=PP_ALIGN.LEFT, bold=False):
    """Add a text box with multiple lines (list of tuples (text, bold, size, color))."""
    txBox = slide.shapes.add_textbox(left, top, width, height)
    tf = txBox.text_frame
    tf.word_wrap = True
    for i, item in enumerate(lines):
        if isinstance(item, str):
            txt, b, sz, clr = item, bold, size, color
        else:
            txt = item[0]
            b = item[1] if len(item) > 1 else bold
            sz = item[2] if len(item) > 2 else size
            clr = item[3] if len(item) > 3 else color
        if i == 0:
            p = tf.paragraphs[0]
        else:
            p = tf.add_paragraph()
        p.text = txt
        p.font.size = PtPptx(sz)
        p.font.bold = b
        p.font.color.rgb = clr
        p.alignment = alignment
        p.space_after = PtPptx(6)
    return txBox


def _add_blue_bar(slide):
    """Add the standard blue header bar."""
    _add_rect(slide, Inches(0), Inches(0), Inches(10), Inches(0.6), BLUE_MAIN)


# ── helpers animación pptx ──────────────────────────────────────────────

QN_P = 'http://schemas.openxmlformats.org/presentationml/2006/main'
QN_A = 'http://schemas.openxmlformats.org/drawingml/2006/main'
QN_R = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'


def _add_transition(slide, effect='fade', speed='medium'):
    """Add slide transition via XML."""
    NSMAP = {'p': QN_P}
    trans_elem = etree.SubElement(slide._element, etree.QName(QN_P, 'transition'))
    inner = etree.SubElement(trans_elem, etree.QName(QN_P, effect))
    spd = etree.SubElement(inner, etree.QName(QN_P, 'spd'))
    spd.set('val', speed)


def _get_shape_id(shape):
    """Get the internal shape ID from a pptx shape."""
    sp = shape._element
    nvSpPr = sp.find(etree.QName(QN_P, 'nvSpPr'))
    if nvSpPr is not None:
        cNvPr = nvSpPr.find(etree.QName(QN_P, 'cNvPr'))
        if cNvPr is not None:
            return cNvPr.get('id')
    return None


def _add_timing_root(slide):
    """Create or return the existing p:timing element on a slide."""
    timing = slide._element.find(etree.QName(QN_P, 'timing'))
    if timing is None:
        timing = etree.SubElement(slide._element, etree.QName(QN_P, 'timing'))
    return timing


def _build_animation_xml(slide, shape_ids, effect_type='fadeIn', delay_increment=0.5):
    """Build p:timing XML for entrance animations on a list of shape IDs.

    Args:
        slide: pptx slide object
        shape_ids: list of shape ID strings
        effect_type: 'fadeIn' | 'flyFromBottom' | 'zoomIn'
        delay_increment: seconds between each shape animation
    """
    timing = _add_timing_root(slide)

    # Clear existing timing content
    for child in list(timing):
        timing.remove(child)

    # ── Build the timing tree ──
    tnLst = etree.SubElement(timing, etree.QName(QN_P, 'tnLst'))
    par_root = etree.SubElement(tnLst, etree.QName(QN_P, 'par'))
    cTn_root = etree.SubElement(par_root, etree.QName(QN_P, 'cTn'))
    cTn_root.set('id', '1')
    cTn_root.set('dur', '2000')
    cTn_root.set('restart', 'never')
    cTn_root.set('nodeType', 'tmRoot')

    childTnLst = etree.SubElement(cTn_root, etree.QName(QN_P, 'childTnLst'))
    seq = etree.SubElement(childTnLst, etree.QName(QN_P, 'seq'))
    cTn_seq = etree.SubElement(seq, etree.QName(QN_P, 'cTn'))
    cTn_seq.set('id', '2')
    cTn_seq.set('dur', '1000')
    cTn_seq.set('repeatCount', 'indefinite')
    cTn_seq.set('nodeType', 'mainSeq')

    childTnLst2 = etree.SubElement(cTn_seq, etree.QName(QN_P, 'childTnLst'))

    # Map effect types to XML attributes
    effect_map = {
        'fadeIn': {'type': 'entrance', 'subtype': 'fadeIn'},
        'flyFromBottom': {'type': 'entrance', 'subtype': 'flyFromBottom'},
        'zoomIn': {'type': 'entrance', 'subtype': 'zoomIn'},
    }
    eff = effect_map.get(effect_type, effect_map['fadeIn'])

    for idx, sid in enumerate(shape_ids):
        delay_sec = idx * delay_increment

        par_anim = etree.SubElement(childTnLst2, etree.QName(QN_P, 'par'))
        cTn_anim = etree.SubElement(par_anim, etree.QName(QN_P, 'cTn'))
        cTn_anim.set('id', str(3 + idx))
        cTn_anim.set('dur', f'{0.8}')
        cTn_anim.set('fill', 'hold')

        stCondLst = etree.SubElement(cTn_anim, etree.QName(QN_P, 'stCondLst'))
        cond = etree.SubElement(stCondLst, etree.QName(QN_P, 'cond'))
        cond.set('delay', f'{delay_sec:.2f}')

        childTnLst_anim = etree.SubElement(cTn_anim, etree.QName(QN_P, 'childTnLst'))

        set_elem = etree.SubElement(childTnLst_anim, etree.QName(QN_P, 'set'))
        attrNameLst = etree.SubElement(set_elem, etree.QName(QN_P, 'attrNameLst'))
        attrName = etree.SubElement(attrNameLst, etree.QName(QN_P, 'attrName'))
        attrName.text = f'ppt:{eff["subtype"]}'

        # Target element reference
        tgtEl = etree.SubElement(set_elem, etree.QName(QN_P, 'tgtEl'))
        spTgt = etree.SubElement(tgtEl, etree.QName(QN_P, 'spTgt'))
        spTgt.set('spid', sid)


def _add_animations_to_slide(slide, shapes, effect='fadeIn', delay_step=0.3):
    """Add entrance animations to a list of shapes on a slide."""
    shape_ids = []
    for s in shapes:
        sid = _get_shape_id(s)
        if sid:
            shape_ids.append(sid)
    if shape_ids:
        try:
            _build_animation_xml(slide, shape_ids, effect, delay_step)
        except Exception:
            pass  # Silently fail if animation XML is invalid


def build_presentacion():
    prs = Presentation()
    prs.slide_width = Inches(10)
    prs.slide_height = Inches(7.5)

    # ═══════════════════════════════════════════════════════════════════════
    # SLIDE 1 — CARÁTULA
    # ═══════════════════════════════════════════════════════════════════════
    slide = prs.slides.add_slide(prs.slide_layouts[6])  # blank
    _add_bg(slide, BLUE_DARK)
    _add_transition(slide, 'fade', 'medium')

    s1_decor = []
    s1_primary = []

    # Círculo decorativo grande (esquina inferior derecha)
    s1_decor.append(_add_circle(slide, Inches(7.0), Inches(5.0), Inches(3.5), BLUE_MAIN))
    # Círculo decorativo pequeño
    s1_decor.append(_add_circle(slide, Inches(-0.5), Inches(-0.5), Inches(1.8), BLUE_MAIN))

    # Logo placeholder (círculo para logo)
    s1_primary.append(_add_circle(slide, Inches(4.2), Inches(1.0), Inches(1.2), WHITE))
    _add_txt(slide, Inches(4.0), Inches(1.2), Inches(1.6), Inches(0.8),
             "M", size=36, bold=True, color=BLUE_MAIN, alignment=PP_ALIGN.CENTER)

    # Título principal
    s1_primary.append(_add_txt(slide, Inches(1.0), Inches(2.5), Inches(8.0), Inches(1.2),
                                "Mesa de Ayuda",
                                size=40, bold=True, color=WHITE, alignment=PP_ALIGN.CENTER))
    s1_primary.append(_add_txt(slide, Inches(1.0), Inches(3.3), Inches(8.0), Inches(0.6),
                                "Sistema de Gestión de Tickets de Soporte Técnico",
                                size=20, bold=False, color=RGBColor(0xBB, 0xCC, 0xDD),
                                alignment=PP_ALIGN.CENTER))

    # Línea dorada decorativa
    s1_primary.append(_add_line(slide, Inches(3.0), Inches(4.2), Inches(4.0), GOLD))

    # Datos personales
    s1_primary.append(_add_txt(slide, Inches(1.5), Inches(4.6), Inches(7.0), Inches(0.5),
                                "Cristobal Ticona Quispe",
                                size=22, bold=True, color=WHITE, alignment=PP_ALIGN.CENTER))
    s1_primary.append(_add_txt(slide, Inches(1.5), Inches(5.1), Inches(7.0), Inches(0.5),
                                "Práctica Profesional",
                                size=18, bold=False, color=RGBColor(0xBB, 0xCC, 0xDD),
                                alignment=PP_ALIGN.CENTER))
    s1_primary.append(_add_txt(slide, Inches(1.5), Inches(5.5), Inches(7.0), Inches(0.5),
                                "21/06/2026",
                                size=18, bold=False, color=RGBColor(0xBB, 0xCC, 0xDD),
                                alignment=PP_ALIGN.CENTER))

    _add_animations_to_slide(slide, s1_decor, 'fadeIn', 0.2)
    _add_animations_to_slide(slide, s1_primary, 'fadeIn', 0.4)

    # ═══════════════════════════════════════════════════════════════════════
    # SLIDE 2 — INTRODUCCIÓN
    # ═══════════════════════════════════════════════════════════════════════
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    _add_bg(slide, WHITE)
    _add_blue_bar(slide)
    _add_transition(slide, 'push', 'medium')

    s2_shapes = []

    s2_shapes.append(_add_txt(slide, Inches(0.5), Inches(0.1), Inches(6.0), Inches(0.5),
                               "Introducción", size=28, bold=True, color=WHITE))

    # Pregunta "gancho" en itálica
    q_shape = _add_txt(slide, Inches(1.0), Inches(1.5), Inches(8.0), Inches(1.5),
                        "¿Cuántas veces un ticket de soporte\nse perdió en un correo o llamada telefónica?",
                        size=26, bold=False, color=BLUE_MAIN, alignment=PP_ALIGN.CENTER, italic=True)
    s2_shapes.append(q_shape)

    # Línea decorativa
    s2_shapes.append(_add_line(slide, Inches(3.5), Inches(3.2), Inches(3.0), BLUE_MAIN, PtPptx(1.5)))

    # Texto explicativo
    s2_shapes.append(_add_txt(slide, Inches(1.5), Inches(3.6), Inches(7.0), Inches(2.5),
                               "Mesa de Ayuda es una aplicación móvil que centraliza el reporte "
                               "y seguimiento de incidencias tecnológicas, permitiendo a los "
                               "usuarios reportar problemas, a los técnicos atenderlos según su "
                               "especialidad, y a los administradores gestionar todo el flujo "
                               "de soporte en tiempo real.",
                               size=18, bold=False, color=TEXT_DARK, alignment=PP_ALIGN.CENTER))

    # Círculo decorativo
    s2_shapes.append(_add_circle(slide, Inches(8.5), Inches(6.5), Inches(1.2),
                                  RGBColor(0xBB, 0xDD, 0xFF)))

    _add_animations_to_slide(slide, s2_shapes, 'fadeIn', 0.3)

    # ═══════════════════════════════════════════════════════════════════════
    # SLIDE 3 — HERRAMIENTAS Y METODOLOGÍA
    # ═══════════════════════════════════════════════════════════════════════
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    _add_bg(slide, WHITE)
    _add_blue_bar(slide)
    _add_transition(slide, 'fade', 'medium')

    s3_header = []
    s3_tools = []
    s3_fases = []

    s3_header.append(_add_txt(slide, Inches(0.5), Inches(0.1), Inches(6.0), Inches(0.5),
                               "Herramientas y Metodología", size=28, bold=True, color=WHITE))

    # ── Columna izquierda: Herramientas ──
    s3_header.append(_add_txt(slide, Inches(0.5), Inches(1.0), Inches(4.0), Inches(0.5),
                               "Herramientas", size=22, bold=True, color=BLUE_MAIN))

    herramientas = [
        ("Flutter 3.x", "UI nativa multiplataforma\nAndroid + iOS desde un solo código"),
        ("NestJS 11", "Backend modular y escalable\ncon TypeScript"),
        ("PostgreSQL 16", "Base de datos relacional\nrobusta y confiable"),
        ("Socket.IO", "Notificaciones en tiempo real\ncanal bidireccional"),
    ]
    y_pos = 1.7
    for name, desc in herramientas:
        # Recuadro de herramienta
        rect = _add_rect(slide, Inches(0.5), Inches(y_pos), Inches(4.0), Inches(1.0),
                         RGBColor(0xE8, 0xF0, 0xFE))
        s3_tools.append(rect)
        s3_tools.append(_add_txt(slide, Inches(0.7), Inches(y_pos + 0.05), Inches(1.5), Inches(0.4),
                                  f"  {name}", size=16, bold=True, color=BLUE_MAIN))
        s3_tools.append(_add_txt(slide, Inches(0.7), Inches(y_pos + 0.45), Inches(3.5), Inches(0.5),
                                  f"  {desc}", size=13, bold=False, color=TEXT_DARK))
        y_pos += 1.15

    # ── Línea separadora vertical ──
    s3_fases.append(_add_rect(slide, Inches(4.9), Inches(1.2), Inches(0.03), Inches(5.5),
                               RGBColor(0xCC, 0xCC, 0xCC)))

    # ── Columna derecha: Metodología ──
    s3_fases.append(_add_txt(slide, Inches(5.3), Inches(1.0), Inches(4.0), Inches(0.5),
                              "Metodología", size=22, bold=True, color=BLUE_MAIN))

    fases = [
        ("1", "Análisis", "Relevamiento de\nrequerimientos (OE1)"),
        ("2", "Diseño", "Arquitectura y\nmodelo BD (OE2)"),
        ("3", "Implementación", "Código frontend\ny backend (OE3)"),
        ("4", "Evaluación", "Pruebas y\n0 errores (OE4)"),
    ]
    y_pos = 1.7
    for num, title, desc in fases:
        # Círculo numerado
        s3_fases.append(_add_circle(slide, Inches(5.4), Inches(y_pos + 0.1), Inches(0.5), BLUE_MAIN))
        s3_fases.append(_add_txt(slide, Inches(5.4), Inches(y_pos + 0.12), Inches(0.5), Inches(0.5),
                                  num, size=18, bold=True, color=WHITE, alignment=PP_ALIGN.CENTER))
        # Título de fase
        s3_fases.append(_add_txt(slide, Inches(6.2), Inches(y_pos), Inches(3.0), Inches(0.4),
                                  title, size=17, bold=True, color=BLUE_MAIN))
        # Descripción
        s3_fases.append(_add_txt(slide, Inches(6.2), Inches(y_pos + 0.4), Inches(3.0), Inches(0.6),
                                  desc, size=13, bold=False, color=TEXT_DARK))
        # Línea conectora (excepto última)
        if num != "4":
            s3_fases.append(_add_rect(slide, Inches(5.62), Inches(y_pos + 0.65), Inches(0.03), Inches(0.5),
                                       BLUE_MAIN))
        y_pos += 1.15

    _add_animations_to_slide(slide, s3_tools, 'fadeIn', 0.2)
    _add_animations_to_slide(slide, s3_fases, 'fadeIn', 0.3)

    # ═══════════════════════════════════════════════════════════════════════
    # SLIDE 4 — PRESENTACIÓN DEL PROYECTO
    # ═══════════════════════════════════════════════════════════════════════
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    _add_bg(slide, WHITE)
    _add_blue_bar(slide)
    _add_transition(slide, 'zoom', 'medium')

    s4_header = []
    s4_grid = []
    s4_valor = []

    s4_header.append(_add_txt(slide, Inches(0.5), Inches(0.1), Inches(6.0), Inches(0.5),
                               "Presentación del Proyecto", size=28, bold=True, color=WHITE))

    # Grid 2x2 de placeholders para capturas
    capturas = [
        ("Inicio de Sesión", "Login con email y\nhuella digital"),
        ("Panel Usuario", "Crear ticket y\nver incidencias"),
        ("Dashboard Técnico", "KPIs y lista\nde tickets"),
        ("Reporte PDF", "Filtros y\ndescarga"),
    ]
    positions = [
        (Inches(0.5), Inches(1.0)),
        (Inches(5.2), Inches(1.0)),
        (Inches(0.5), Inches(3.8)),
        (Inches(5.2), Inches(3.8)),
    ]
    for (px, py), (title, desc) in zip(positions, capturas):
        # Recuadro placeholder
        s4_grid.append(_add_rect(slide, px, py, Inches(4.2), Inches(2.3),
                                  RGBColor(0xF5, 0xF5, 0xF5)))
        # Borde
        s4_grid.append(_add_rect(slide, px, py, Inches(4.2), Inches(0.04),
                                  BLUE_MAIN))
        # Texto
        s4_grid.append(_add_txt(slide, px + Inches(0.3), py + Inches(0.3), Inches(3.6), Inches(0.4),
                                 f"📱 {title}", size=16, bold=True, color=BLUE_MAIN))
        s4_grid.append(_add_txt(slide, px + Inches(0.3), py + Inches(0.8), Inches(3.6), Inches(1.0),
                                 desc, size=14, bold=False, color=TEXT_DARK))
        s4_grid.append(_add_txt(slide, px + Inches(0.3), py + Inches(1.8), Inches(3.6), Inches(0.3),
                                 "[Agregar captura]", size=11, bold=False,
                                 color=RGBColor(0xAA, 0xAA, 0xAA), italic=True))

    # Recuadro destacado: Valor diferencial
    s4_valor.append(_add_rect(slide, Inches(0.5), Inches(6.3), Inches(9.0), Inches(0.9),
                               RGBColor(0xFF, 0xF8, 0xE1)))
    s4_valor.append(_add_rect(slide, Inches(0.5), Inches(6.3), Inches(0.08), Inches(0.9),
                               GOLD))
    s4_valor.append(_add_txt(slide, Inches(0.9), Inches(6.35), Inches(8.5), Inches(0.8),
                              "⭐ Valor diferencial: Autenticación biométrica + Notificaciones en tiempo real "
                              "(Socket.IO) + Reportes PDF con fondo personalizado",
                              size=15, bold=True, color=BLUE_MAIN, alignment=PP_ALIGN.LEFT))

    _add_animations_to_slide(slide, s4_grid, 'fadeIn', 0.15)
    _add_animations_to_slide(slide, s4_valor, 'fadeIn', 0.3)

    # ═══════════════════════════════════════════════════════════════════════
    # SLIDE 5 — CONCLUSIÓN
    # ═══════════════════════════════════════════════════════════════════════
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    _add_bg(slide, WHITE)
    _add_blue_bar(slide)
    _add_transition(slide, 'fade', 'medium')

    s5_logros = []
    s5_nums = []
    s5_final = []

    s5_logros.append(_add_txt(slide, Inches(0.5), Inches(0.1), Inches(6.0), Inches(0.5),
                               "Conclusiones", size=28, bold=True, color=WHITE))

    # Checkmarks de objetivos
    logros = [
        "Objetivo General: App móvil funcional con 3 roles operativos",
        "OE1 - Análisis: Identificados requerimientos funcionales y no funcionales",
        "OE2 - Diseño: Arquitectura 3 capas con 11 tablas en BD",
        "OE3 - Implementación: 6 módulos backend + 17 rutas frontend",
        "OE4 - Evaluación: 0 errores en flutter analyze y npm run build",
    ]
    y_pos = 1.2
    for logro in logros:
        s5_logros.append(_add_txt(slide, Inches(0.8), Inches(y_pos), Inches(8.5), Inches(0.5),
                                   f"✅  {logro}", size=16, bold=False, color=TEXT_DARK))
        y_pos += 0.6

    # Números clave en grande
    s5_nums.append(_add_line(slide, Inches(0.8), Inches(4.6), Inches(8.4),
                              RGBColor(0xDD, 0xDD, 0xDD)))

    nums = [
        ("49", "archivos\nTypeScript"),
        ("71", "archivos\nDart"),
        ("13", "endpoints\nREST"),
        ("0", "errores\nbuild"),
    ]
    x_pos = Inches(0.8)
    for val, label in nums:
        s5_nums.append(_add_txt(slide, x_pos, Inches(4.8), Inches(2.0), Inches(0.7),
                                 val, size=36, bold=True, color=BLUE_MAIN, alignment=PP_ALIGN.CENTER))
        s5_nums.append(_add_txt(slide, x_pos, Inches(5.5), Inches(2.0), Inches(0.6),
                                 label, size=13, bold=False, color=TEXT_DARK, alignment=PP_ALIGN.CENTER))
        x_pos += Inches(2.3)

    # Recuadro resumen final
    s5_final.append(_add_rect(slide, Inches(1.5), Inches(6.3), Inches(7.0), Inches(0.8),
                               RGBColor(0xE8, 0xF5, 0xE9)))
    s5_final.append(_add_txt(slide, Inches(1.8), Inches(6.4), Inches(6.5), Inches(0.6),
                              "Aplicación funcional desplegada en Android con 3 roles operativos",
                              size=16, bold=True, color=GREEN, alignment=PP_ALIGN.CENTER))

    _add_animations_to_slide(slide, s5_logros, 'flyFromBottom', 0.2)
    _add_animations_to_slide(slide, s5_nums, 'fadeIn', 0.3)
    _add_animations_to_slide(slide, s5_final, 'fadeIn', 0.2)

    # ═══════════════════════════════════════════════════════════════════════
    # SLIDE 6 — ANÉCDOTA O EXPERIENCIA
    # ═══════════════════════════════════════════════════════════════════════
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    _add_bg(slide, WHITE)
    _add_blue_bar(slide)
    _add_transition(slide, 'push', 'medium')

    s6 = []

    s6.append(_add_txt(slide, Inches(0.5), Inches(0.1), Inches(6.0), Inches(0.5),
                        "Experiencia", size=28, bold=True, color=WHITE))

    # Cita destacada con barra lateral
    s6.append(_add_rect(slide, Inches(0.8), Inches(1.3), Inches(8.4), Inches(1.5),
                         LIGHT_BLUE_BG))
    s6.append(_add_rect(slide, Inches(0.8), Inches(1.3), Inches(0.12), Inches(1.5),
                         BLUE_MAIN))

    s6.append(_add_txt(slide, Inches(1.3), Inches(1.5), Inches(7.5), Inches(1.0),
                        "\"El bug de TypeORM que duplicaba las relaciones al hacer save()\"",
                        size=22, bold=True, color=BLUE_MAIN, italic=True, alignment=PP_ALIGN.LEFT))

    # Texto de la historia
    s6.append(_add_txt(slide, Inches(1.0), Inches(3.2), Inches(8.0), Inches(2.5),
                        "Al guardar un ticket, TypeORM no sincronizaba la FK y la relación "
                        "al mismo tiempo. El ticket se creaba pero el estado quedaba "
                        "inconsistente, causando errores al mostrar el detalle.\n\n"
                        "La solución fue asignar EXPLÍCITAMENTE ambos campos antes del "
                        "save():\n"
                        "• ticket.estadoId = 1\n"
                        "• ticket.estado = { id: 1 } (como any)\n\n"
                        "Fue un recordatorio de que nunca hay que asumir que el ORM "
                        "hace magia por sí solo.",
                        size=16, bold=False, color=TEXT_DARK, alignment=PP_ALIGN.LEFT))

    # Lección aprendida
    s6.append(_add_rect(slide, Inches(1.0), Inches(6.0), Inches(8.0), Inches(1.0),
                         RGBColor(0xFD, 0xF2, 0xE9)))
    s6.append(_add_txt(slide, Inches(1.3), Inches(6.1), Inches(7.5), Inches(0.7),
                        "💡 Lección: Conocer el funcionamiento interno del ORM es clave "
                        "para evitar bugs difíciles de detectar.",
                        size=16, bold=True, color=TEXT_DARK, alignment=PP_ALIGN.LEFT))

    _add_animations_to_slide(slide, s6, 'fadeIn', 0.25)

    # ── Save ──
    path = os.path.join(OUTPUT_DIR, "Presentacion_Defensa.pptx")
    prs.save(path)
    return path


# ═══════════════════════════════════════════════════════════════════════════
# MAIN
# ═══════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    os.makedirs(OUTPUT_DIR, exist_ok=True)

    print("Generando Informe_Proyecto.docx...")
    path1 = build_informe()
    print(f"  OK Creado: {path1}")

    print("Generando Manual_Usuario.docx...")
    path2 = build_manual()
    print(f"  OK Creado: {path2}")

    print("Generando Proyecto_de_Pasantia.docx...")
    path3 = build_pasantia()
    print(f"  OK Creado: {path3}")

    print("Generando Presentacion_Defensa.pptx...")
    path4 = build_presentacion()
    print(f"  OK Creado: {path4}")

    print("\nDocumentos generados exitosamente!")
    print(f"  => {path1}")
    print(f"  => {path2}")
    print(f"  => {path3}")
    print(f"  => {path4}")
    print("\nLos contenidos están basados en el código real del proyecto.")
    print("Agrega tus capturas de pantalla y portadas personalizadas.")

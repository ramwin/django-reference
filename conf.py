# Configuration file for the Sphinx documentation builder.
#
# For the full list of built-in configuration values, see the documentation:
# https://www.sphinx-doc.org/en/master/usage/configuration.html

import os

# -- Project information -----------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#project-information

project = 'django文档'
copyright = '2024, Xiang Wang'
author = 'Xiang Wang'

# -- General configuration ---------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#general-configuration

extensions = [
        "myst_parser",
        "sphinx.ext.todo",
        "sphinx.ext.autodoc",
        "sphinxcontrib.mermaid",
        ]

templates_path = ['_templates']
exclude_patterns = [
        '_build',
        '.DS_Store',
        '.git',
        'Thumbs.db',
        'AGENTS.md',
        ]

language = 'zh_CN'

# -- Options for HTML output -------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#options-for-html-output

html_theme = 'sphinx_rtd_theme'
html_static_path = ['_static']
source_suffix = {
    '.rst': 'restructuredtext',
    '.md': 'markdown',
}
myst_heading_anchors = 7
myst_enable_extensions = [
        "attrs_inline",
        "colon_fence",
        "strikethrough",
        "tasklist",
        "deflist",
        "fieldlist",
]
suppress_warnings = ["myst.header", "myst.xref_missing"]
html_css_files = [
        "custom.css"
        ]
todo_include_todos = True
latex_use_xindy = True
smartquotes = True
# mermaid / elk / d3 优先用本地资源:构建前在 _static/ 里 npm install。
# 没装 node_modules 时自动回退官方 CDN,避免图表页静默 404。
# 本地路径相对 html_static_path(即 _static/);d3 走 add_js_file 是原样 URL,必须是绝对路径。
_static_node_modules = os.path.join(os.path.dirname(__file__), "_static", "node_modules")
if os.path.exists(os.path.join(_static_node_modules, "mermaid", "dist", "mermaid.esm.min.mjs")):
    mermaid_use_local = "node_modules/mermaid/dist/mermaid.esm.min.mjs"
if os.path.exists(os.path.join(_static_node_modules, "@mermaid-js", "layout-elk", "dist",
                               "mermaid-layout-elk.esm.min.mjs")):
    mermaid_elk_use_local = "node_modules/@mermaid-js/layout-elk/dist/mermaid-layout-elk.esm.min.mjs"
if os.path.exists(os.path.join(_static_node_modules, "d3", "dist", "d3.min.js")):
    d3_use_local = "/_static/node_modules/d3/dist/d3.min.js"

# 注意:init_config 里的 theme 会被扩展的 mermaid_light_theme/mermaid_dark_theme 覆盖,
# 想用 theme=base 就得在这里写 mermaid_light_theme
mermaid_init_config = {
  'themeVariables': {
    'fontSize': '40px',
  }
}
mermaid_light_theme = "base"
mermaid_version = "11.2.0"
mermaid_include_elk = True
mermaid_d3_zoom = True

#!/bin/bash

NOTEBOOK="$1"

# 1. Convert notebook to LaTeX
jupyter nbconvert --to latex "$NOTEBOOK"

# 2. Get base filename (no extension)
BASENAME=$(basename "$NOTEBOOK" .ipynb)

# 3. Change font size to 11pt in LaTeX file
sed -i '' 's/\\documentclass\[[0-9]*pt/\\documentclass[11pt/' "${BASENAME}.tex"

# 4. Add wider margins
if grep -q '\\usepackage.*{geometry}' "${BASENAME}.tex"; then
    sed -i '' 's/\\usepackage\[[^]]*\]{geometry}/\\usepackage[margin=0.2in]{geometry}/' "${BASENAME}.tex"
    sed -i '' 's/\\usepackage{geometry}/\\usepackage[margin=0.2in]{geometry}/' "${BASENAME}.tex"
else
    sed -i '' '/\\documentclass/a\
\\usepackage[margin=0.2in]{geometry}
' "${BASENAME}.tex"
fi

# 5. Remove header/footer on the first page
sed -i '' '/\\maketitle/d' "${BASENAME}.tex"
sed -i '' -E 's/\\title\{[^}]*\}/\\title{}/' "${BASENAME}.tex"
sed -i '' -E 's/\\date\{[^}]*\}/\\date{}/'  "${BASENAME}.tex"
sed -i '' -E 's/\\author\{[^}]*\}/\\author{}/' "${BASENAME}.tex"

# 6. Make sure amsmath/amssymb are loaded (once), then define \reals, etc.
#    Insert after \documentclass if not already present.
if ! grep -q '\\usepackage{amsmath}' "${BASENAME}.tex"; then
  sed -i '' '/\\documentclass/a\
\\usepackage{amsmath}\
\\usepackage{amssymb}
' "${BASENAME}.tex"
fi

# 7. Add simple math macros if missing
if ! grep -q '\\newcommand{\\reals}' "${BASENAME}.tex"; then
  sed -i '' '/\\begin{document}/i\
\\newcommand{\\reals}{\\mathbb{R}}\
\\newcommand{\\integers}{\\mathbb{Z}}\
\\newcommand{\\naturals}{\\mathbb{N}}\
\\newcommand{\\ones}{\\mathbf{1}}\
\\newcommand{\\zeros}{\\mathbf{0}}
' "${BASENAME}.tex"
fi

# 8. Make each subsection start on a new page
sed -i '' -E '/^[[:space:]]*\\subsection(\*?)(\[[^]]*\])?\{.*\}/i\
\\clearpage
' "${BASENAME}.tex" 2>/dev/null || true

# 9. Clean up titles.
sed -i '' -E 's#\\begin\{center\}[[:space:]]*\\rule\{[^}]*\\linewidth\}\{0\.5pt\}[[:space:]]*\\end\{center\}#\\noindent\\rule{\\linewidth}{0.5pt}#g' "${BASENAME}.tex"

# 10. Reset counter

sed -i '' '/\\begin{document}/a\
\\setcounter{section}{0}\
\\setcounter{subsection}{-1}
' "${BASENAME}.tex"

# 8. Compile LaTeX to PDF
pdflatex "${BASENAME}.tex"

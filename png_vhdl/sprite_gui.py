#!/usr/bin/env python3
"""
sprite_gui.py
PNG to VHDL Sprite Converter GUI
Uses tkinter for GUI and ctypes to interface with C backend
"""

import tkinter as tk
from tkinter import ttk, filedialog, messagebox, scrolledtext
import ctypes
import os
import sys
from PIL import Image, ImageTk
import tempfile
import re

class SpriteConverterGUI:
    def __init__(self, root):
        self.root = root
        self.root.title("PNG to VHDL Sprite Converter")
        self.root.geometry("1200x800")
        
        # Load C library
        self.lib = None
        self.load_library()
        
        # Current state
        self.current_image = None
        self.current_image_path = None
        self.generated_vhdl = ""
        
        self.setup_ui()
    
    def load_library(self):
        """Load the C shared library"""
        lib_paths = [
            "./libsprite_converter.so",
            "./libsprite_converter.dylib",
            os.path.join(os.path.dirname(__file__), "libsprite_converter.so"),
            os.path.join(os.path.dirname(__file__), "libsprite_converter.dylib"),
        ]
        
        for path in lib_paths:
            try:
                self.lib = ctypes.CDLL(path)
                
                # Set up function signatures
                self.lib.generate_vhdl_sprite.argtypes = [
                    ctypes.c_char_p,  # raw_file
                    ctypes.c_int,     # img_width
                    ctypes.c_int,     # img_height
                    ctypes.c_int,     # sprite_width
                    ctypes.c_int,     # sprite_height
                    ctypes.c_char_p,  # entity_name
                    ctypes.c_int,     # max_colors
                    ctypes.c_int,     # transparency_threshold
                ]
                self.lib.generate_vhdl_sprite.restype = ctypes.c_char_p
                
                self.lib.parse_vhdl_preview.argtypes = [
                    ctypes.c_char_p,                        # vhdl_code
                    ctypes.POINTER(ctypes.c_uint8),         # rgba_out
                    ctypes.POINTER(ctypes.c_int),           # out_width
                    ctypes.POINTER(ctypes.c_int),           # out_height
                    ctypes.c_int,                           # max_size
                ]
                self.lib.parse_vhdl_preview.restype = ctypes.c_int
                
                print(f"Loaded library from: {path}")
                return
            except OSError as e:
                continue
        
        print("Warning: Could not load C library. Using Python fallback.")
        self.lib = None
    
    def setup_ui(self):
        """Set up the GUI components"""
        # Main container
        main_frame = ttk.Frame(self.root, padding="10")
        main_frame.grid(row=0, column=0, sticky="nsew")
        self.root.columnconfigure(0, weight=1)
        self.root.rowconfigure(0, weight=1)
        
        # Left panel - Controls
        left_frame = ttk.LabelFrame(main_frame, text="Controls", padding="10")
        left_frame.grid(row=0, column=0, sticky="nsew", padx=5, pady=5)
        
        # File selection
        ttk.Label(left_frame, text="Source:").grid(row=0, column=0, sticky="w")
        self.file_var = tk.StringVar(value="No file selected")
        ttk.Label(left_frame, textvariable=self.file_var, width=30).grid(row=0, column=1, sticky="w")
        ttk.Button(left_frame, text="Load PNG", command=self.load_png).grid(row=0, column=2, padx=5)
        ttk.Button(left_frame, text="Load VHDL", command=self.load_vhdl).grid(row=0, column=3, padx=5)
        
        # Sprite dimensions
        ttk.Label(left_frame, text="Sprite Width:").grid(row=1, column=0, sticky="w", pady=5)
        self.width_var = tk.IntVar(value=32)
        self.width_spin = ttk.Spinbox(left_frame, from_=8, to=128, textvariable=self.width_var, width=10)
        self.width_spin.grid(row=1, column=1, sticky="w")
        
        ttk.Label(left_frame, text="Sprite Height:").grid(row=2, column=0, sticky="w", pady=5)
        self.height_var = tk.IntVar(value=32)
        self.height_spin = ttk.Spinbox(left_frame, from_=8, to=128, textvariable=self.height_var, width=10)
        self.height_spin.grid(row=2, column=1, sticky="w")
        
        # Entity name
        ttk.Label(left_frame, text="Entity Name:").grid(row=3, column=0, sticky="w", pady=5)
        self.entity_var = tk.StringVar(value="sprite")
        ttk.Entry(left_frame, textvariable=self.entity_var, width=20).grid(row=3, column=1, sticky="w")
        
        # Max colors
        ttk.Label(left_frame, text="Max Colors:").grid(row=4, column=0, sticky="w", pady=5)
        self.colors_var = tk.IntVar(value=16)
        ttk.Spinbox(left_frame, from_=2, to=16, textvariable=self.colors_var, width=10).grid(row=4, column=1, sticky="w")
        
        # Transparency threshold
        ttk.Label(left_frame, text="Alpha Threshold:").grid(row=5, column=0, sticky="w", pady=5)
        self.alpha_var = tk.IntVar(value=128)
        ttk.Scale(left_frame, from_=0, to=255, variable=self.alpha_var, orient="horizontal", length=150).grid(row=5, column=1, sticky="w")
        ttk.Label(left_frame, textvariable=self.alpha_var, width=4).grid(row=5, column=2, sticky="w")
        
        # Generate button
        ttk.Button(left_frame, text="Generate VHDL", command=self.generate_vhdl).grid(row=6, column=0, columnspan=2, pady=10)
        ttk.Button(left_frame, text="Save VHDL", command=self.save_vhdl).grid(row=6, column=2, padx=5, pady=10)
        ttk.Button(left_frame, text="Save PNG", command=self.save_png).grid(row=6, column=3, padx=5, pady=10)
        
        # Preview panels
        preview_frame = ttk.Frame(main_frame)
        preview_frame.grid(row=0, column=1, sticky="nsew", padx=5, pady=5)
        main_frame.columnconfigure(1, weight=1)
        main_frame.rowconfigure(0, weight=1)
        
        # Source preview
        src_frame = ttk.LabelFrame(preview_frame, text="Source Image", padding="5")
        src_frame.grid(row=0, column=0, sticky="nsew", padx=5)
        self.src_canvas = tk.Canvas(src_frame, width=256, height=256, bg="#333333")
        self.src_canvas.pack()
        self.src_label = ttk.Label(src_frame, text="No image loaded")
        self.src_label.pack()
        
        # Output preview
        out_frame = ttk.LabelFrame(preview_frame, text="VHDL Preview", padding="5")
        out_frame.grid(row=0, column=1, sticky="nsew", padx=5)
        self.out_canvas = tk.Canvas(out_frame, width=256, height=256, bg="#333333")
        self.out_canvas.pack()
        self.out_label = ttk.Label(out_frame, text="No VHDL generated")
        self.out_label.pack()
        
        preview_frame.columnconfigure(0, weight=1)
        preview_frame.columnconfigure(1, weight=1)
        
        # VHDL code view
        code_frame = ttk.LabelFrame(main_frame, text="VHDL Code", padding="5")
        code_frame.grid(row=1, column=0, columnspan=2, sticky="nsew", padx=5, pady=5)
        main_frame.rowconfigure(1, weight=1)
        
        self.code_text = scrolledtext.ScrolledText(code_frame, height=15, font=("Courier", 10))
        self.code_text.pack(fill="both", expand=True)
    
    def load_png(self):
        """Load a PNG file"""
        filepath = filedialog.askopenfilename(
            filetypes=[("PNG files", "*.png"), ("All files", "*.*")]
        )
        if filepath:
            try:
                self.current_image = Image.open(filepath).convert("RGBA")
                self.current_image_path = filepath
                self.file_var.set(os.path.basename(filepath))
                
                # Update default sprite size based on image
                self.width_var.set(min(self.current_image.width, 64))
                self.height_var.set(min(self.current_image.height, 64))
                
                # Update entity name based on filename
                name = os.path.splitext(os.path.basename(filepath))[0]
                name = re.sub(r'[^a-zA-Z0-9_]', '_', name)
                if name[0].isdigit():
                    name = 'sprite_' + name
                self.entity_var.set(name)
                
                self.update_source_preview()
                self.src_label.config(text=f"{self.current_image.width}x{self.current_image.height}")
            except Exception as e:
                messagebox.showerror("Error", f"Could not load image: {e}")
    
    def load_vhdl(self):
        """Load an existing VHDL sprite file"""
        filepath = filedialog.askopenfilename(
            filetypes=[("VHDL files", "*.vhdl *.vhd"), ("All files", "*.*")]
        )
        if filepath:
            try:
                with open(filepath, 'r') as f:
                    self.generated_vhdl = f.read()
                self.file_var.set(os.path.basename(filepath))
                self.code_text.delete("1.0", tk.END)
                self.code_text.insert("1.0", self.generated_vhdl)
                
                # Parse VHDL and show preview in BOTH panels
                preview_img, num_colors = self.parse_vhdl_to_image_with_info(self.generated_vhdl)
                if preview_img:
                    # Set as current image so it can be re-exported
                    self.current_image = preview_img
                    self.current_image_path = filepath
                    
                    # Update dimensions from parsed image
                    self.width_var.set(preview_img.width)
                    self.height_var.set(preview_img.height)
                    
                    # Update color count
                    self.colors_var.set(num_colors)
                    
                    # Update entity name from filename
                    name = os.path.splitext(os.path.basename(filepath))[0]
                    name = re.sub(r'[^a-zA-Z0-9_]', '_', name)
                    if name and name[0].isdigit():
                        name = 'sprite_' + name
                    self.entity_var.set(name)
                    
                    # Show in source panel
                    self.update_source_preview()
                    self.src_label.config(text=f"{preview_img.width}x{preview_img.height}, {num_colors} colors (from VHDL)")
                
                # Also update the VHDL preview panel
                self.update_vhdl_preview()
            except Exception as e:
                messagebox.showerror("Error", f"Could not load VHDL: {e}")
    
    def update_source_preview(self):
        """Update the source image preview"""
        if self.current_image is None:
            return
        
        # Create checkerboard background for transparency
        preview_size = (256, 256)
        checker = Image.new("RGBA", preview_size, (100, 100, 100, 255))
        for y in range(0, preview_size[1], 16):
            for x in range(0, preview_size[0], 16):
                if (x // 16 + y // 16) % 2:
                    for dy in range(16):
                        for dx in range(16):
                            if x + dx < preview_size[0] and y + dy < preview_size[1]:
                                checker.putpixel((x + dx, y + dy), (60, 60, 60, 255))
        
        # Resize image to fit preview
        img = self.current_image.copy()
        img.thumbnail(preview_size, Image.Resampling.NEAREST)
        
        # Center on checkerboard
        offset = ((preview_size[0] - img.width) // 2, (preview_size[1] - img.height) // 2)
        checker.paste(img, offset, img)
        
        self.src_photo = ImageTk.PhotoImage(checker)
        self.src_canvas.delete("all")
        self.src_canvas.create_image(128, 128, image=self.src_photo)
    
    def generate_vhdl(self):
        """Generate VHDL code from the loaded image"""
        if self.current_image is None:
            messagebox.showwarning("Warning", "Please load an image first")
            return
        
        sprite_w = self.width_var.get()
        sprite_h = self.height_var.get()
        entity_name = self.entity_var.get()
        max_colors = self.colors_var.get()
        alpha_thresh = self.alpha_var.get()
        
        if self.lib is not None:
            # Use C library
            try:
                # Save image as raw RGBA to temp file
                with tempfile.NamedTemporaryFile(suffix='.raw', delete=False) as f:
                    raw_path = f.name
                    raw_data = self.current_image.tobytes()
                    f.write(raw_data)
                
                result = self.lib.generate_vhdl_sprite(
                    raw_path.encode(),
                    self.current_image.width,
                    self.current_image.height,
                    sprite_w,
                    sprite_h,
                    entity_name.encode(),
                    max_colors,
                    alpha_thresh
                )
                
                self.generated_vhdl = result.decode('utf-8')
                os.unlink(raw_path)
                
            except Exception as e:
                messagebox.showerror("Error", f"C library error: {e}\nUsing Python fallback.")
                self.generated_vhdl = self.generate_vhdl_python(sprite_w, sprite_h, entity_name, max_colors, alpha_thresh)
        else:
            # Python fallback
            self.generated_vhdl = self.generate_vhdl_python(sprite_w, sprite_h, entity_name, max_colors, alpha_thresh)
        
        self.code_text.delete("1.0", tk.END)
        self.code_text.insert("1.0", self.generated_vhdl)
        self.update_vhdl_preview()
    
    def generate_vhdl_python(self, sprite_w, sprite_h, entity_name, max_colors, alpha_thresh):
        """Pure Python VHDL generation fallback"""
        img = self.current_image.resize((sprite_w, sprite_h), Image.Resampling.NEAREST)
        pixels = list(img.getdata())
        
        # Build palette
        palette = [(0, 0, 0)]  # Index 0 = transparent
        indices = []
        
        for r, g, b, a in pixels:
            if a < alpha_thresh:
                indices.append(0)
            else:
                # Quantize to 4-bit
                qr = r >> 4
                qg = g >> 4
                qb = b >> 4
                
                # Find in palette
                found = -1
                for i, (pr, pg, pb) in enumerate(palette):
                    if pr == qr and pg == qg and pb == qb:
                        found = i
                        break
                
                if found >= 0:
                    indices.append(found)
                elif len(palette) < max_colors:
                    indices.append(len(palette))
                    palette.append((qr, qg, qb))
                else:
                    # Find closest
                    best = 0
                    best_dist = float('inf')
                    for i, (pr, pg, pb) in enumerate(palette):
                        dist = (pr-qr)**2 + (pg-qg)**2 + (pb-qb)**2
                        if dist < best_dist:
                            best_dist = dist
                            best = i
                    indices.append(best)
        
        # Generate VHDL
        vhdl = []
        vhdl.append(f"--=============================================================================")
        vhdl.append(f"-- @file {entity_name}.vhdl")
        vhdl.append(f"--=============================================================================")
        vhdl.append(f"-- Auto-generated sprite: {sprite_w}x{sprite_h} pixels, {len(palette)} colors")
        vhdl.append(f"--=============================================================================\n")
        vhdl.append("LIBRARY ieee;")
        vhdl.append("USE ieee.std_logic_1164.ALL;")
        vhdl.append("USE ieee.numeric_std.ALL;\n")
        vhdl.append(f"ENTITY {entity_name} IS")
        vhdl.append("    GENERIC (")
        vhdl.append("        COORD_BW : NATURAL := 10;")
        vhdl.append("        COLOR_BW : NATURAL := 4")
        vhdl.append("    );")
        vhdl.append("    PORT (")
        vhdl.append("        XCoordxDI  : IN unsigned(COORD_BW - 1 DOWNTO 0);")
        vhdl.append("        YCoordxDI  : IN unsigned(COORD_BW - 1 DOWNTO 0);")
        vhdl.append("        SpriteXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);")
        vhdl.append("        SpriteYxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);")
        vhdl.append("        BGRedxSI   : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);")
        vhdl.append("        BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);")
        vhdl.append("        BGBluexSI  : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);")
        vhdl.append("        RedxSO     : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);")
        vhdl.append("        GreenxSO   : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);")
        vhdl.append("        BluexSO    : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)")
        vhdl.append("    );")
        vhdl.append(f"END ENTITY {entity_name};\n")
        vhdl.append(f"ARCHITECTURE rtl OF {entity_name} IS\n")
        vhdl.append(f"    TYPE sprite_row_t IS ARRAY (0 TO {sprite_w-1}) OF INTEGER RANGE 0 TO {len(palette)-1};")
        vhdl.append(f"    TYPE sprite_rom_t IS ARRAY (0 TO {sprite_h-1}) OF sprite_row_t;\n")
        vhdl.append("    CONSTANT SPRITE_ROM : sprite_rom_t := (")
        
        for y in range(sprite_h):
            row = indices[y*sprite_w:(y+1)*sprite_w]
            row_str = ", ".join(str(v) for v in row)
            comma = "," if y < sprite_h - 1 else ""
            vhdl.append(f"        ({row_str}){comma}")
        
        vhdl.append("    );\n")
        vhdl.append(f"    CONSTANT SPRITE_SIZE : NATURAL := {max(sprite_w, sprite_h)};\n")
        vhdl.append("    SIGNAL SprXxD : unsigned(COORD_BW - 1 DOWNTO 0);")
        vhdl.append("    SIGNAL SprYxD : unsigned(COORD_BW - 1 DOWNTO 0);")
        vhdl.append(f"    SIGNAL PixelValuexD : INTEGER RANGE 0 TO {len(palette)-1};\n")
        vhdl.append("BEGIN\n")
        vhdl.append("    SprXxD <= XCoordxDI - SpriteXxDI;")
        vhdl.append("    SprYxD <= YCoordxDI - SpriteYxDI;\n")
        vhdl.append("    PixelValuexD <= SPRITE_ROM(to_integer(SprYxD))(to_integer(SprXxD));\n")
        vhdl.append("    p_sprite : PROCESS (ALL)")
        vhdl.append("    BEGIN")
        vhdl.append("        RedxSO <= BGRedxSI;")
        vhdl.append("        GreenxSO <= BGGreenxSI;")
        vhdl.append("        BluexSO <= BGBluexSI;\n")
        vhdl.append("        IF (XCoordxDI >= SpriteXxDI AND")
        vhdl.append(f"            XCoordxDI < SpriteXxDI + to_unsigned({sprite_w}, COORD_BW) AND")
        vhdl.append("            YCoordxDI >= SpriteYxDI AND")
        vhdl.append(f"            YCoordxDI < SpriteYxDI + to_unsigned({sprite_h}, COORD_BW)) THEN\n")
        vhdl.append("            CASE PixelValuexD IS")
        
        for i, (r, g, b) in enumerate(palette[1:], 1):
            vhdl.append(f"                WHEN {i} =>")
            vhdl.append(f'                    RedxSO   <= "{r:04b}";')
            vhdl.append(f'                    GreenxSO <= "{g:04b}";')
            vhdl.append(f'                    BluexSO  <= "{b:04b}";\n')
        
        vhdl.append("                WHEN OTHERS =>")
        vhdl.append("                    NULL;")
        vhdl.append("            END CASE;")
        vhdl.append("        END IF;")
        vhdl.append("    END PROCESS;\n")
        vhdl.append("END ARCHITECTURE rtl;")
        
        return "\n".join(vhdl)
    
    def update_vhdl_preview(self):
        """Update the VHDL preview by parsing the generated code"""
        if not self.generated_vhdl:
            return
        
        # Parse VHDL to extract sprite data
        try:
            preview_img = self.parse_vhdl_to_image(self.generated_vhdl)
            if preview_img:
                # Create checkerboard background
                preview_size = (256, 256)
                checker = Image.new("RGBA", preview_size, (100, 100, 100, 255))
                for y in range(0, preview_size[1], 16):
                    for x in range(0, preview_size[0], 16):
                        if (x // 16 + y // 16) % 2:
                            for dy in range(16):
                                for dx in range(16):
                                    if x + dx < preview_size[0] and y + dy < preview_size[1]:
                                        checker.putpixel((x + dx, y + dy), (60, 60, 60, 255))
                
                # Scale up for visibility
                scale = min(preview_size[0] // preview_img.width, preview_size[1] // preview_img.height)
                scale = max(1, min(scale, 8))
                scaled = preview_img.resize((preview_img.width * scale, preview_img.height * scale), 
                                           Image.Resampling.NEAREST)
                
                offset = ((preview_size[0] - scaled.width) // 2, (preview_size[1] - scaled.height) // 2)
                checker.paste(scaled, offset, scaled)
                
                self.out_photo = ImageTk.PhotoImage(checker)
                self.out_canvas.delete("all")
                self.out_canvas.create_image(128, 128, image=self.out_photo)
                self.out_label.config(text=f"{preview_img.width}x{preview_img.height}")
        except Exception as e:
            self.out_label.config(text=f"Parse error: {e}")
    
    def parse_vhdl_to_image_with_info(self, vhdl_code):
        """Parse VHDL sprite code and create an image, also return color count"""
        # Find dimensions
        width = height = 0
        
        # Try different ROM type patterns
        for pattern in [r'sprite_row_t IS ARRAY \(0 TO (\d+)\)',
                       r'potato_row_t IS ARRAY \(0 TO (\d+)\)']:
            match = re.search(pattern, vhdl_code)
            if match:
                width = int(match.group(1)) + 1
                break
        
        for pattern in [r'sprite_rom_t IS ARRAY \(0 TO (\d+)\)',
                       r'potato_rom_t IS ARRAY \(0 TO (\d+)\)']:
            match = re.search(pattern, vhdl_code)
            if match:
                height = int(match.group(1)) + 1
                break
        
        if width == 0 or height == 0:
            return None, 0
        
        # Parse palette from WHEN clauses - more flexible pattern
        palette = [(0, 0, 0, 0)]  # Index 0 = transparent
        
        # Find all WHEN blocks and extract colors
        # Pattern handles various whitespace and formatting styles
        when_blocks = re.split(r'WHEN\s+', vhdl_code, flags=re.IGNORECASE)
        
        for block in when_blocks[1:]:  # Skip first split (before any WHEN)
            # Get the index number
            idx_match = re.match(r'(\d+)\s*=>', block)
            if not idx_match:
                continue
            idx = int(idx_match.group(1))
            if idx == 0 or idx >= 16:
                continue
            
            # Extract RGB values - look for the binary strings after each color signal
            red_match = re.search(r'RedxSO\s*<=\s*"([01]{4})"', block, re.IGNORECASE)
            green_match = re.search(r'GreenxSO\s*<=\s*"([01]{4})"', block, re.IGNORECASE)
            blue_match = re.search(r'BluexSO\s*<=\s*"([01]{4})"', block, re.IGNORECASE)
            
            if red_match and green_match and blue_match:
                r = int(red_match.group(1), 2) * 17
                g = int(green_match.group(1), 2) * 17
                b = int(blue_match.group(1), 2) * 17
                
                while len(palette) <= idx:
                    palette.append((255, 0, 255, 255))
                palette[idx] = (r, g, b, 255)
        
        num_colors = len(palette)
        
        # Parse ROM data
        rom_match = re.search(r'CONSTANT (?:SPRITE|POTATO)_ROM\s*:\s*\w+\s*:=\s*\((.*?)\);', 
                             vhdl_code, re.DOTALL | re.IGNORECASE)
        if not rom_match:
            return None, 0
        
        rom_data = rom_match.group(1)
        
        # Extract rows
        rows = []
        row_pattern = r'\(([^)]+)\)'
        for row_match in re.finditer(row_pattern, rom_data):
            row_str = row_match.group(1)
            row = [int(x.strip()) for x in row_str.split(',') if x.strip().isdigit()]
            if len(row) == width:
                rows.append(row)
        
        if len(rows) != height:
            # Try to handle doubled rows (as in ball_sprite)
            if len(rows) == height * 2:
                rows = rows[::2]
            else:
                return None, 0
        
        # Create image
        img = Image.new("RGBA", (width, height))
        for y, row in enumerate(rows):
            for x, idx in enumerate(row):
                if idx < len(palette):
                    img.putpixel((x, y), palette[idx])
                else:
                    img.putpixel((x, y), (255, 0, 255, 255))
        
        return img, num_colors
    
    def parse_vhdl_to_image(self, vhdl_code):
        """Parse VHDL sprite code and create an image (wrapper)"""
        img, _ = self.parse_vhdl_to_image_with_info(vhdl_code)
        return img
    
    def save_vhdl(self):
        """Save the generated VHDL to a file"""
        if not self.generated_vhdl:
            messagebox.showwarning("Warning", "No VHDL code to save")
            return
        
        filepath = filedialog.asksaveasfilename(
            defaultextension=".vhdl",
            filetypes=[("VHDL files", "*.vhdl *.vhd"), ("All files", "*.*")],
            initialfile=f"{self.entity_var.get()}.vhdl"
        )
        if filepath:
            try:
                with open(filepath, 'w') as f:
                    f.write(self.generated_vhdl)
                messagebox.showinfo("Success", f"Saved to {filepath}")
            except Exception as e:
                messagebox.showerror("Error", f"Could not save file: {e}")
    
    def save_png(self):
        """Save the current image as PNG (useful for VHDL to PNG conversion)"""
        if self.current_image is None:
            messagebox.showwarning("Warning", "No image to save")
            return
        
        filepath = filedialog.asksaveasfilename(
            defaultextension=".png",
            filetypes=[("PNG files", "*.png"), ("All files", "*.*")],
            initialfile=f"{self.entity_var.get()}.png"
        )
        if filepath:
            try:
                self.current_image.save(filepath, "PNG")
                messagebox.showinfo("Success", f"Saved to {filepath}")
            except Exception as e:
                messagebox.showerror("Error", f"Could not save file: {e}")


def main():
    root = tk.Tk()
    app = SpriteConverterGUI(root)
    root.mainloop()


if __name__ == "__main__":
    main()

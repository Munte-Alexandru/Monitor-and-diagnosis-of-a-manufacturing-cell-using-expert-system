import tkinter as tk
from tkinter import simpledialog, messagebox, scrolledtext
import clips

class ClipsGUI:
    def __init__(self, root):
        self.root = root
        self.root.title("Manufacturing Cell - CLIPS GUI")
        self.env = clips.Environment()
        self.env.load("proiect_main.clp")
        self.env.reset()

        self.build_interface()
        self.update_facts()
        self.update_rules()

    def build_interface(self):
        # Left panel - facts
        self.facts_text = scrolledtext.ScrolledText(self.root, width=60, height=30)
        self.facts_text.grid(row=0, column=0, padx=10, pady=10, sticky='n')

        # Right panel - rules
        self.rules_text = scrolledtext.ScrolledText(self.root, width=60, height=30)
        self.rules_text.grid(row=0, column=2, padx=10, pady=10, sticky='n')

        # Middle panel - buttons
        frame = tk.Frame(self.root)
        frame.grid(row=0, column=1, padx=10, pady=10, sticky='n')

        buttons = [
            ("Set Storage S1", self.set_storage_s1),
            ("Set Storage S2", self.set_storage_s2),
            ("Set Conveyor", self.set_conveyor),
            ("Set Goal", self.set_goal),
            ("Add Sensors", self.add_sensors),
            ("Add Optimaster", self.add_optimaster),
            ("Add Worktable", self.add_worktable),
            ("Toggle Machine Tool Error", self.add_machine_tool),
            ("Modify Robot", self.modify_robot),
            ("Run One Step", self.run_one_step),
            ("Reset Program", self.reset_clips)
        ]

        for text, cmd in buttons:
            tk.Button(frame, text=text, width=22, command=cmd).pack(pady=4)

    def update_facts(self):
        self.facts_text.delete(1.0, tk.END)
        for fact in self.env.facts():
            self.facts_text.insert(tk.END, str(fact) + "\n")
        self.root.after(2000, self.update_facts)

    def update_rules(self):
        self.rules_text.delete(1.0, tk.END)
        try:
            activations = list(self.env.activations())
            if activations:
                for activation in activations:
                    self.rules_text.insert(tk.END, str(activation) + "\n")
            else:
                self.rules_text.insert(tk.END, "No active rules\n")
        except Exception:
            self.rules_text.insert(tk.END, "Could not access activations\n")
        self.root.after(2000, self.update_rules)

    def set_storage_s1(self):
        values = simpledialog.askstring("Storage S1", "Enter parts (e.g., a 1 divider b 2 divider):")
        if values:
            self._replace_fact("storage", "s1", values)

    def set_storage_s2(self):
        values = simpledialog.askstring("Storage S2", "Enter parts (e.g., 0 1 divider):")
        if values:
            self._replace_fact("storage", "s2", values)

    def set_conveyor(self):
        values = simpledialog.askstring("Conveyor", "Enter 3 part values:")
        if values:
            self._replace_fact("conveyor", None, values)

    def set_goal(self):
        values = simpledialog.askstring("Goal", "Enter goal part types (e.g., 2 3):")
        if values:
            self._replace_fact("goal", None, values)

    def add_sensors(self):
        while True:
            val = simpledialog.askstring("Add Sensor", "Enter sensor (type index value):")
            if not val:
                break
            tokens = val.split()
            if len(tokens) == 3:
                self.env.assert_string(f"(senzor {' '.join(tokens)})")

    def add_optimaster(self):
        # Ensure only one optimaster fact exists
        for f in list(self.env.facts()):
            if "optimaster" in str(f):
                f.retract()
        val = simpledialog.askstring("Add Optimaster", "Enter optimaster fact (e.g., optimaster scrap 1 1):")
        if val:
            self.env.assert_string(f"({val})")

    def add_worktable(self):
        val = simpledialog.askstring("Add Worktable", "Enter worktable fact (e.g., worktable free):")
        if val:
            self.env.assert_string(f"({val})")

    def add_machine_tool(self):
        found = False
        for f in list(self.env.facts()):
            if "machine_tool" in str(f) and "idle" in str(f):
                f.retract()
                self.env.assert_string("(machine_tool error)")
                found = True
                break
        if not found:
            messagebox.showinfo("Info", "No idle machine_tool found to toggle.")

    def modify_robot(self):
        robot_id = simpledialog.askstring("Robot ID", "Enter robot ID (e.g., 1400):")
        destination = simpledialog.askstring("Destination", "Enter destination (e.g., s1, worktable):")
        part = simpledialog.askstring("Piece", "Enter piece name (e.g., 1, 2):")

        if robot_id and destination and part:
            self._retract_robot(robot_id)
            self.env.assert_string(f"(Robot {robot_id} {destination} {part})")

    def _retract_robot(self, robot_id):
        for f in list(self.env.facts()):
            if f.template.name == "Robot" and robot_id in str(f):
                f.retract()

    def run_one_step(self):
        self.env.run(1)

    def reset_clips(self):
        self.env.reset()
        self.env.load("proiect_main.clp")

    def _replace_fact(self, fact_type, prefix, values):
        for f in list(self.env.facts()):
            if fact_type in str(f) and (prefix is None or prefix in str(f)):
                f.retract()
        args = f" {prefix} {values}" if prefix else f" {values}"
        self.env.assert_string(f"({fact_type}{args})")

    def _retract_facts(self, template_name):
        for f in list(self.env.facts()):
            if template_name in str(f):
                f.retract()

if __name__ == "__main__":
    root = tk.Tk()
    app = ClipsGUI(root)
    root.mainloop()

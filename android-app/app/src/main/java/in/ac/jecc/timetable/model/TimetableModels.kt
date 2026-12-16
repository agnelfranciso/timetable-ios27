package `in`.ac.jecc.timetable.model

import android.content.Context
import androidx.compose.ui.graphics.Color
import `in`.ac.jecc.timetable.ui.theme.AppleColors

enum class SlotType { THEORY, LAB, ACTIVITY, BREAK, LUNCH, FREE }

data class SubjectInfo(
    val key: String,
    val nba: String,
    val code: String,
    val name: String,
    val short: String,
    val credits: Int,
    val type: SlotType,
    val faculty: String,
    val facultyList: List<String>,
    val color: Color,
    val note: String = ""
)

data class PeriodSlot(
    val start: String,
    val end: String,
    val ref: String,
    val suffix: String = "",
    val label: String = "",
    val labDay: String = "",
    val note: String = ""
)

data class ResolvedSlot(
    val slot: PeriodSlot,
    val subject: SubjectInfo,
    val displayShort: String,
    val displayName: String,
    val note: String
)

enum class PeElective(val id: String, val label: String) {
    UNSPECIFIED("unspecified", "Unassigned (PE-1 · Both)"),
    BLOCKCHAIN("blockchain", "Blockchain Technologies (25CCT412)"),
    AIML("aiml", "AI & ML (25CCT413)")
}

enum class LabChoice(val id: String, val label: String) {
    BOTH("both", "OS Lab / DBMS Lab"),
    OS("os", "OS Lab (25CSLA07)"),
    DBMS("dbms", "DBMS Lab (25CSLA08)")
}

data class UserPrefs(
    val pe: PeElective = PeElective.UNSPECIFIED,
    val monLab: LabChoice = LabChoice.BOTH,
    val thuLab: LabChoice = LabChoice.BOTH,
    val is24Hour: Boolean = false,
    val isDark: Boolean = false,
    val showSeconds: Boolean = true,
    val showAvatars: Boolean = true,
    val compactRows: Boolean = false,
    val busMode: Boolean = true,
    val reduceMotion: Boolean = false
)

object TimetableData {
    val dayNames = listOf("Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday")
    val weekdays = listOf(1, 2, 3, 4, 5)

    val facultyPhotos = mapOf(
        "Ms. Sandhya P S" to "images/sandhya-ps.jpg",
        "Ms. Geetha P V" to "images/geetha-pv.jpg",
        "Mr. Thomas George K" to "images/thomas-george.jpg",
        "Ms. Urmila M M" to "images/urmila-mm.jpg",
        "Ms. Remya M" to "images/remya-m.jpg",
        "Dr. Resmi A M" to "images/resmi-am.jpg",
        "Mr. Saju C J" to "images/saju-cj.jpg",
        "Ms. Sagna L T" to "images/sagna-lt.jpg",
        "Ms. Aswani P" to "images/aswani-p.jpg",
        "Dr. Sweety Thomas" to "images/sweety-thomas.jpg",
        "Mr. Joyel P R" to "images/joyel-pr.jpg"
    )

    val subjects: Map<String, SubjectInfo> = mapOf(
        "MIS" to SubjectInfo(
            "MIS", "C201", "25MAT401", "Mathematics for Information Science-4", "MIS", 3,
            SlotType.THEORY, "Ms. Sandhya P S", listOf("Ms. Sandhya P S"), AppleColors.Indigo
        ),
        "DBMS" to SubjectInfo(
            "DBMS", "C202", "25CST402", "Database Management Systems", "DBMS", 4,
            SlotType.THEORY, "Ms. Geetha P V / Mr. Thomas George K",
            listOf("Ms. Geetha P V", "Mr. Thomas George K"), AppleColors.Blue
        ),
        "OS" to SubjectInfo(
            "OS", "C203", "25CST403", "Operating Systems", "OS", 4,
            SlotType.THEORY, "Ms. Urmila M M / Ms. Remya M",
            listOf("Ms. Urmila M M", "Ms. Remya M"), AppleColors.Green
        ),
        "COA" to SubjectInfo(
            "COA", "C204", "25CSZA04", "Computer Organization and Architecture", "COA", 4,
            SlotType.THEORY, "Dr. Resmi A M / Mr. Saju C J",
            listOf("Dr. Resmi A M", "Mr. Saju C J"), AppleColors.Orange
        ),
        "ELE1" to SubjectInfo(
            "ELE1", "C205", "25CCT412 / 25CCT413", "PE-1 (Blockchain Tech / AI & ML)", "ELE 1", 3,
            SlotType.THEORY, "Ms. Sagna L T / Ms. Aswani P",
            listOf("Ms. Sagna L T", "Ms. Aswani P"), AppleColors.Purple
        ),
        "EESD" to SubjectInfo(
            "EESD", "C206", "25HUT347", "Engineering Ethics and Sustainable Development", "EE&SD", 2,
            SlotType.THEORY, "Dr. Sweety Thomas", listOf("Dr. Sweety Thomas"), AppleColors.Pink
        ),
        "OSLAB" to SubjectInfo(
            "OSLAB", "C207", "25CSLA07", "Operating Systems Lab", "OS Lab", 2,
            SlotType.LAB, "Ms. Urmila M M / Mr. Thomas George K",
            listOf("Ms. Urmila M M", "Mr. Thomas George K"), AppleColors.Teal
        ),
        "DBMSLAB" to SubjectInfo(
            "DBMSLAB", "C208", "25CSLA08", "DBMS Lab", "DBMS Lab", 2,
            SlotType.LAB, "Ms. Geetha P V / Mr. Joyel P R",
            listOf("Ms. Geetha P V", "Mr. Joyel P R"), AppleColors.Teal
        ),
        "COMBOLAB" to SubjectInfo(
            "COMBOLAB", "C207 / C208", "25CSLA07 / 25CSLA08", "OS Lab / DBMS Lab", "OS / DBMS Lab", 2,
            SlotType.LAB, "OS: Ms. Urmila M M, Mr. Thomas George K · DBMS: Ms. Geetha P V, Mr. Joyel P R",
            listOf("Ms. Urmila M M", "Mr. Thomas George K", "Ms. Geetha P V", "Mr. Joyel P R"),
            AppleColors.Teal,
            "Exact lab group split is not specified in the PDF. Set your batch in Settings."
        ),
        "HONOR" to SubjectInfo(
            "HONOR", "—", "No Honor / Minor", "Free · No Honor / Minor (Day Done!)", "Free (Day Done)", 0,
            SlotType.FREE, "No Honor / Minor opted — free after 2:10 PM!", emptyList(), AppleColors.Green,
            "You have no Honor/Minor, so your Wednesday wraps up at 2:10 PM!"
        ),
        "SKILL" to SubjectInfo(
            "SKILL", "—", "Block", "Skill Development / Self Learning / Mentoring", "Skill / Mentoring", 0,
            SlotType.ACTIVITY, "Mentoring / PTLIB: Ms. Urmila M M & Ms. Geetha P V",
            listOf("Ms. Urmila M M", "Ms. Geetha P V"), AppleColors.Gray,
            "Continuous Thursday afternoon block (1:20 – 4:00 PM) in the official timetable."
        ),
        "PT" to SubjectInfo(
            "PT", "—", "Activity", "Physical Training (PT)", "PT", 0,
            SlotType.ACTIVITY, "Physical Education / Dept.", emptyList(), AppleColors.Yellow
        ),
        "BREAK" to SubjectInfo(
            "BREAK", "—", "—", "Break", "Break", 0,
            SlotType.BREAK, "", emptyList(), AppleColors.Gray
        ),
        "LUNCH" to SubjectInfo(
            "LUNCH", "—", "—", "Lunch Break", "Lunch", 0,
            SlotType.LUNCH, "", emptyList(), AppleColors.Orange
        )
    )

    val catalogKeys = listOf("MIS", "DBMS", "OS", "COA", "ELE1", "EESD", "OSLAB", "DBMSLAB")

    val schedule: Map<Int, List<PeriodSlot>> = mapOf(
        1 to listOf(
            PeriodSlot("09:00", "09:50", "COA"),
            PeriodSlot("09:50", "10:40", "OS", suffix = "(T)", note = "Tutorial hour (T) for Operating Systems."),
            PeriodSlot("10:40", "10:50", "BREAK", label = "First Break"),
            PeriodSlot("10:50", "11:40", "ELE1"),
            PeriodSlot("11:40", "12:30", "DBMS"),
            PeriodSlot("12:30", "13:20", "LUNCH", label = "Lunch Break · 50m"),
            PeriodSlot("13:20", "16:00", "COMBOLAB", labDay = "mon", note = "Continuous afternoon lab (1:20 – 4:00 PM) with no break in between.")
        ),
        2 to listOf(
            PeriodSlot("09:00", "09:50", "OS"),
            PeriodSlot("09:50", "10:40", "COA", suffix = "(R)", note = "Project-Based Learning hour (R)."),
            PeriodSlot("10:40", "10:50", "BREAK", label = "First Break"),
            PeriodSlot("10:50", "11:40", "COA", suffix = "(R)", note = "Project-Based Learning hour (R)."),
            PeriodSlot("11:40", "12:30", "DBMS"),
            PeriodSlot("12:30", "13:20", "LUNCH", label = "Lunch Break · 50m"),
            PeriodSlot("13:20", "14:10", "EESD"),
            PeriodSlot("14:10", "14:20", "BREAK", label = "Evening Break"),
            PeriodSlot("14:20", "15:10", "ELE1"),
            PeriodSlot("15:10", "16:00", "MIS")
        ),
        3 to listOf(
            PeriodSlot("09:00", "09:50", "DBMS"),
            PeriodSlot("09:50", "10:40", "MIS"),
            PeriodSlot("10:40", "10:50", "BREAK", label = "First Break"),
            PeriodSlot("10:50", "11:40", "COA"),
            PeriodSlot("11:40", "12:30", "EESD"),
            PeriodSlot("12:30", "13:20", "LUNCH", label = "Lunch Break · 50m"),
            PeriodSlot("13:20", "14:10", "ELE1"),
            PeriodSlot("14:10", "14:20", "BREAK", label = "Evening Break"),
            PeriodSlot("14:20", "15:10", "HONOR"),
            PeriodSlot("15:10", "16:00", "HONOR")
        ),
        4 to listOf(
            PeriodSlot("09:00", "09:50", "MIS"),
            PeriodSlot("09:50", "12:30", "COMBOLAB", labDay = "thu", note = "Continuous morning lab (9:50 AM – 12:30 PM) with no break in between."),
            PeriodSlot("12:30", "13:20", "LUNCH", label = "Lunch Break · 50m"),
            PeriodSlot("13:20", "16:00", "SKILL", note = "Continuous Thursday afternoon block (1:20 – 4:00 PM).")
        ),
        5 to listOf(
            PeriodSlot("09:00", "09:50", "COA"),
            PeriodSlot("09:50", "10:40", "OS"),
            PeriodSlot("10:40", "10:50", "BREAK", label = "First Break"),
            PeriodSlot("10:50", "11:40", "ELE1"),
            PeriodSlot("11:40", "12:30", "PT"),
            PeriodSlot("12:30", "13:50", "LUNCH", label = "Long Lunch · 80m"),
            PeriodSlot("13:50", "14:30", "MIS"),
            PeriodSlot("14:30", "14:40", "BREAK", label = "Evening Break"),
            PeriodSlot("14:40", "15:20", "DBMS", suffix = "(T)", note = "Tutorial hour (T) for Database Management Systems."),
            PeriodSlot("15:20", "16:00", "OS")
        )
    )

    fun resolve(slot: PeriodSlot, prefs: UserPrefs): ResolvedSlot {
        var sub = subjects[slot.ref] ?: subjects.getValue("BREAK")
        if (slot.ref == "ELE1") {
            sub = when (prefs.pe) {
                PeElective.BLOCKCHAIN -> sub.copy(code = "25CCT412", name = "Introduction to Blockchain Technologies", short = "Blockchain")
                PeElective.AIML -> sub.copy(code = "25CCT413", name = "Introduction to AI and ML", short = "AI & ML")
                PeElective.UNSPECIFIED -> sub
            }
        }
        if (slot.ref == "COMBOLAB") {
            val choice = if (slot.labDay == "mon") prefs.monLab else prefs.thuLab
            if (choice == LabChoice.OS) sub = subjects.getValue("OSLAB")
            if (choice == LabChoice.DBMS) sub = subjects.getValue("DBMSLAB")
        }
        val dShort = slot.label.ifEmpty { if (slot.suffix.isNotEmpty()) "${sub.short} ${slot.suffix}" else sub.short }
        val dName = slot.label.ifEmpty { if (slot.suffix.isNotEmpty()) "${sub.name} ${slot.suffix}" else sub.name }
        return ResolvedSlot(slot, sub, dShort, dName, slot.note.ifEmpty { sub.note })
    }

    fun isClassSlot(slot: PeriodSlot): Boolean =
        slot.ref != "BREAK" && slot.ref != "LUNCH" && slot.ref != "HONOR"
}

class PrefsStore(context: Context) {
    private val sp = context.getSharedPreferences("jec_timetable_ios", Context.MODE_PRIVATE)

    fun load(): UserPrefs = UserPrefs(
        pe = PeElective.entries.firstOrNull { it.id == sp.getString("pe", "unspecified") } ?: PeElective.UNSPECIFIED,
        monLab = LabChoice.entries.firstOrNull { it.id == sp.getString("monLab", "both") } ?: LabChoice.BOTH,
        thuLab = LabChoice.entries.firstOrNull { it.id == sp.getString("thuLab", "both") } ?: LabChoice.BOTH,
        is24Hour = sp.getBoolean("is24Hour", false),
        isDark = sp.getBoolean("isDark", false),
        showSeconds = sp.getBoolean("showSeconds", true),
        showAvatars = sp.getBoolean("showAvatars", true),
        compactRows = sp.getBoolean("compactRows", false),
        busMode = sp.getBoolean("busMode", true),
        reduceMotion = sp.getBoolean("reduceMotion", false)
    )

    fun save(prefs: UserPrefs) {
        sp.edit()
            .putString("pe", prefs.pe.id)
            .putString("monLab", prefs.monLab.id)
            .putString("thuLab", prefs.thuLab.id)
            .putBoolean("is24Hour", prefs.is24Hour)
            .putBoolean("isDark", prefs.isDark)
            .putBoolean("showSeconds", prefs.showSeconds)
            .putBoolean("showAvatars", prefs.showAvatars)
            .putBoolean("compactRows", prefs.compactRows)
            .putBoolean("busMode", prefs.busMode)
            .putBoolean("reduceMotion", prefs.reduceMotion)
            .apply()
    }

    fun clearAllNotes() {
        val e = sp.edit()
        sp.all.keys.filter { it.startsWith("note_") }.forEach { e.remove(it) }
        e.apply()
    }

    fun getNote(day: Int, start: String): String = sp.getString("note_${day}_$start", "") ?: ""

    fun saveNote(day: Int, start: String, note: String) {
        if (note.isBlank()) sp.edit().remove("note_${day}_$start").apply()
        else sp.edit().putString("note_${day}_$start", note.trim()).apply()
    }
}

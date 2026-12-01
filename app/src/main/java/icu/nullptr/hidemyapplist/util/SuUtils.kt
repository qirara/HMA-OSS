package icu.nullptr.hidemyapplist.util

object SuUtils {

    fun execPrivileged(cmd: String): Boolean {
        return try {
            // Pass the whole command as one argument of `su -c`. The single string form is split
            // on spaces, so the result would depend on whether the su implementation joins the
            // arguments after -c again (Magisk and KernelSU/BakaSU do, others may not).
            val exec = Runtime.getRuntime().exec(arrayOf("su", "-c", cmd))
            exec.waitFor()
            return exec.exitValue() == 0
        } catch (_: Throwable) {
            false
        }
    }
}

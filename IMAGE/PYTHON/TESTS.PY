# TESTS.PY - tests unitaires avec unittest (F5 les lance)
import unittest


def est_palindrome(s):
    s = "".join(c.lower() for c in s if c.isalnum())
    return s == s[::-1]


class TestPalindrome(unittest.TestCase):
    def test_simple(self):
        self.assertTrue(est_palindrome("radar"))

    def test_phrase(self):
        self.assertTrue(est_palindrome("Esope reste ici et se repose"))

    def test_faux(self):
        self.assertFalse(est_palindrome("python"))

    def test_vide(self):
        self.assertTrue(est_palindrome(""))


if __name__ == "__main__":
    unittest.main()

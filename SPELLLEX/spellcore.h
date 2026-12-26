int spell_open(const char *path);
void spell_close(void);
int spell_check(const char *word);
int spell_suggest(const char *word);
const char *spell_get(int n);
unsigned long spell_count(void);
const char *spell_entry(unsigned long i);

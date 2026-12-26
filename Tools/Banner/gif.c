// Сборщик GIF для живых баннеров: сырые кадры rgb0 из stdin, гифка в файл.
//   gif <ширина> <высота> <задержка, сотые секунды> <файл.gif> [порог 0…8] [зерно: соседние цвета ближе этого не смешиваем, 0…10] [цветов в кадре, до 255] [уступка 0…12] [кадров вхолостую]
// Уступка: насколько цвет точки может отойти от исходного, если так строка сжимается лучше. Неподвижных точек не касается.
// Точки цвета фона (левый и правый верхний угол), чёрные и белые всегда пишутся точно: иначе за движением остаётся бледный след.
// Вхолостую: подай круг дважды и назови его длину. Первый кадр тогда продолжает последний, и на стыке ничего не вздрагивает.
// У каждого кадра своя палитра. Неподвижное не переписывается, поэтому фон всегда точного цвета и не мерцает.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
typedef unsigned char u8; typedef unsigned int u32;
enum { CELLS = 1 << 18, K = 255, CLEAR = 255 };
static int W, H; static u8 *src, *kept, *shown, *index_; static FILE *out;
static float pal[256][3]; static u8 p8[256][3];
static u32 *count; static double (*sum)[3]; static int *used, nused;
static short *near1, *near2; static float grain; static int colours = K; static u8 bayer[8][8];
static inline int cell(const u8 *p) { return (p[0] >> 2) << 12 | (p[1] >> 2) << 6 | p[2] >> 2; }

static u8 fixed[4][3]; static int nf;
static inline int exact(const u8 *p) { for (int i = 0; i < nf; i++) if (p[0] == fixed[i][0] && p[1] == fixed[i][1] && p[2] == fixed[i][2]) return i; return -1; }
/* ---------- палитра: деление по самой длинной стороне, потом уточнение ---------- */
typedef struct { int a, n; double err; int axis; } Box;
static int sortAxis; static float (*pt)[3]; static float *wt; static int *ord;
static int cmp(const void *a, const void *b) { float d = pt[*(int *)a][sortAxis] - pt[*(int *)b][sortAxis]; return d < 0 ? -1 : d > 0; }
static void measure(Box *b) {
    double m[3] = {0}, v[3] = {0}, w = 0;
    for (int i = b->a; i < b->a + b->n; i++) { int q = ord[i]; w += wt[q]; for (int c = 0; c < 3; c++) { m[c] += wt[q] * pt[q][c]; v[c] += wt[q] * pt[q][c] * pt[q][c]; } }
    b->err = 0; b->axis = 0; double best = -1;
    for (int c = 0; c < 3; c++) { double e = v[c] - m[c] * m[c] / w; b->err += e; if (e > best) { best = e; b->axis = c; } }
    if (b->n < 2) b->err = -1;
}
static int palette(void) {
    for (int i = 0; i < nused; i++) { int q = used[i]; for (int c = 0; c < 3; c++) pt[i][c] = sum[q][c] / count[q]; wt[i] = powf(count[q], 0.6f); ord[i] = i; }
    static Box box[256]; int n = 1; box[0] = (Box){0, nused, 0, 0}; measure(box);
    while (n < colours - nf) {
        int b = 0; for (int i = 1; i < n; i++) if (box[i].err > box[b].err) b = i;
        if (box[b].err <= 0.01) break;
        sortAxis = box[b].axis; qsort(ord + box[b].a, box[b].n, sizeof(int), cmp);
        double t = 0, h = 0; for (int i = 0; i < box[b].n; i++) t += wt[ord[box[b].a + i]];
        int k = 0; while (k < box[b].n - 1 && h + wt[ord[box[b].a + k]] <= t / 2) h += wt[ord[box[b].a + k++]];
        if (k < 1) k = 1;
        box[n] = (Box){box[b].a + k, box[b].n - k, 0, 0}; box[b].n = k; measure(&box[b]); measure(&box[n++]);
    }
    for (int i = 0; i < nf; i++) for (int c = 0; c < 3; c++) pal[i][c] = fixed[i][c];
    for (int b = 0; b < n; b++) { double m[3] = {0}, w = 0; for (int i = box[b].a; i < box[b].a + box[b].n; i++) { w += wt[ord[i]]; for (int c = 0; c < 3; c++) m[c] += wt[ord[i]] * pt[ord[i]][c]; } for (int c = 0; c < 3; c++) pal[nf + b][c] = m[c] / w; }
    n += nf;
    for (int round = 0; round < 4; round++) {
        static double m[256][4]; memset(m, 0, sizeof m);
        for (int i = 0; i < nused; i++) {
            float best = 1e9; int b = 0;
            for (int k = 0; k < n; k++) { float x = pt[i][0] - pal[k][0], y = pt[i][1] - pal[k][1], z = pt[i][2] - pal[k][2], d = x * x + y * y + z * z; if (d < best) { best = d; b = k; } }
            for (int c = 0; c < 3; c++) m[b][c] += wt[i] * pt[i][c]; m[b][3] += wt[i];
        }
        for (int k = nf; k < n; k++) if (m[k][3] > 0) for (int c = 0; c < 3; c++) pal[k][c] = m[k][c] / m[k][3];
    }
    for (int k = 0; k < n; k++) for (int c = 0; c < 3; c++) { p8[k][c] = (u8)lrintf(pal[k][c]); pal[k][c] = p8[k][c]; }
    return n;
}
/* Для цвета ищем пару соседей из палитры, смесь которых ближе всего к нему. */
static void pair(int q, int n, float grain) {
    float m[3]; for (int c = 0; c < 3; c++) m[c] = sum[q][c] / count[q];
    float best = 1e9; int a = 0, b = -1;
    for (int k = 0; k < n; k++) { float x = m[0] - pal[k][0], y = m[1] - pal[k][1], z = m[2] - pal[k][2], d = x * x + y * y + z * z; if (d < best) { best = d; a = k; } }
    float low = best;
    for (int k = 0; k < n; k++) if (k != a) {
        float v[3], l = 0, t = 0; for (int c = 0; c < 3; c++) { v[c] = pal[k][c] - pal[a][c]; l += v[c] * v[c]; t += v[c] * (m[c] - pal[a][c]); }
        if (l < 1 || l < grain * grain || l > 900 || t <= 0) continue;
        t = t / l; if (t > 1) t = 1; float d = 0.02f * l;
        for (int c = 0; c < 3; c++) { float e = m[c] - pal[a][c] - t * v[c]; d += e * e; }
        if (d < low) { low = d; b = k; }
    }
    near1[q] = a; near2[q] = b;
}
/* ---------- запись ---------- */
static u8 block[256]; static int nb; static u32 acc; static int bits;
static void byte_(int v) { block[1 + nb++] = v; if (nb == 255) { block[0] = 255; fwrite(block, 1, 256, out); nb = 0; } }
static void code(int v, int size) { acc |= (u32)v << bits; bits += size; while (bits >= 8) { byte_(acc & 255); acc >>= 8; bits -= 8; } }
static void u16_(int v) { fputc(v & 255, out); fputc(v >> 8, out); }
static int yield_;
static inline int far_(const u8 *a, const u8 *b) { int d = 0; for (int c = 0; c < 3; c++) { int e = abs(a[c] - b[c]); if (e > d) d = e; } return d; }
static void lzw(int x0, int y0, int w, int h, int first) {
    static short down[4096], side[4096]; static u8 sym[4096];      // дерево уже встреченных цепочек
    fputc(8, out); nb = 0; acc = 0; bits = 0; memset(down, -1, sizeof down);
    int size = 9, next = 258, cur = -1; code(256, size);
    for (int y = y0; y < y0 + h; y++) for (int x = x0; x < x0 + w; x++) {
        size_t i = (size_t)y * W + x; int c = index_[i], hit = -1; const u8 *p = src + 4 * i;
        if (cur >= 0) for (int k = down[cur]; k >= 0; k = side[k]) if (sym[k] == c) { hit = k; break; }
        if (cur >= 0 && hit < 0 && yield_ && !first && exact(p) < 0) {
            int top = p[0] > p[1] ? p[0] : p[1]; if (p[2] > top) top = p[2];
            int best = (top < 48 ? (yield_ + 1) / 2 : yield_) + 1;
            for (int k = down[cur]; k >= 0; k = side[k]) { int d = far_(p, sym[k] == CLEAR ? shown + 4 * i : p8[sym[k]]); if (d < best) { best = d; hit = k; } }
            if (hit >= 0) { c = sym[hit]; if (c != CLEAR) { memcpy(kept + 4 * i, p8[c], 3); memcpy(shown + 4 * i, p8[c], 3); c |= 256; } }
        }
        if (c & 256) c &= 255; else if (c != CLEAR) { memcpy(kept + 4 * i, p, 3); memcpy(shown + 4 * i, p8[c], 3); }
        if (cur < 0) { cur = c; continue; }
        if (hit >= 0) { cur = hit; continue; }
        code(cur, size);
        if (next < 4096) { sym[next] = c; side[next] = down[cur]; down[cur] = next; if (next == 1 << size) size++; next++; }
        else { code(256, size); memset(down, -1, sizeof down); size = 9; next = 258; }
        cur = c;
    }
    code(cur, size); code(257, size); if (bits) byte_(acc & 255);
    if (nb) { block[0] = nb; fwrite(block, 1, nb + 1, out); } fputc(0, out);
}
int main(int argc, char **argv) {
    W = atoi(argv[1]); H = atoi(argv[2]); int delay = atoi(argv[3]), slack = argc > 5 ? atoi(argv[5]) : 3; grain = argc > 6 ? atof(argv[6]) : 0; if (argc > 7) colours = atoi(argv[7]); if (argc > 8) yield_ = atoi(argv[8]); int warm = argc > 9 ? atoi(argv[9]) : 0; out = fopen(argv[4], "wb"); size_t N = (size_t)W * H;
    src = malloc(N * 4); kept = malloc(N * 4); shown = malloc(N * 4); index_ = malloc(N);
    count = calloc(CELLS, 4); sum = calloc(CELLS, sizeof *sum); used = malloc(CELLS * sizeof(int)); near1 = malloc(CELLS * 2); near2 = malloc(CELLS * 2); pt = malloc(CELLS * sizeof *pt); wt = malloc(CELLS * 4); ord = malloc(CELLS * 4);
    for (int y = 0; y < 8; y++) for (int x = 0; x < 8; x++) { int v = 0; for (int b = 0; b < 3; b++) v |= (((x ^ y) >> b & 1) << 1 | (y >> b & 1)) << 2 * (2 - b); bayer[y][x] = v; }
    fwrite("GIF89a", 1, 6, out); u16_(W); u16_(H); fputc(0x70, out); fputc(0, out); fputc(0, out);
    fwrite("\x21\xFF\x0BNETSCAPE2.0\x03\x01\x00\x00\x00", 1, 19, out);
    FILE *real = out, *null_ = fopen("/dev/null", "wb"); u8 *true_ = malloc(N * 4); if (warm) out = null_;
    for (int f = 0; fread(src, 1, N * 4, stdin) == N * 4; f++) {
        int full = !f;
    again:;
        if (f == 0) { memcpy(fixed[0], src + ((size_t)W * 40 + 40) * 4, 3); memset(fixed[1], 0, 3); memset(fixed[2], 255, 3); memcpy(fixed[3], src + ((size_t)W * 40 + W - 41) * 4, 3); nf = 4; }
        int x0 = W, y0 = H, x1 = -1, y1 = -1; nused = 0;
        for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) {
            size_t i = (size_t)y * W + x; const u8 *p = src + 4 * i, *k = kept + 4 * i, *s = shown + 4 * i;
            if (!full) {
                // Не трогаем точку, пока исходный цвет почти тот же, что был при её записи. В тенях глаз строже.
                int top = p[0] > p[1] ? p[0] : p[1]; if (p[2] > top) top = p[2]; int free_ = top < 48 ? slack / 2 : slack;
                int d = 0, e = 0; for (int c = 0; c < 3; c++) { int a = abs(p[c] - k[c]), b = abs(p[c] - s[c]); if (a > d) d = a; if (b > e) e = b; }
                if (exact(p) >= 0 ? !e : d <= free_ || e <= 1) { index_[i] = CLEAR; continue; }
            }
            index_[i] = 0; int q = cell(p); if (!count[q]++) used[nused++] = q; for (int c = 0; c < 3; c++) sum[q][c] += p[c];
            if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y;
        }
        int n = 0;
        if (x1 < 0) { x0 = y0 = x1 = y1 = 0; memset(p8, 0, sizeof p8); }
        else {
            n = palette(); for (int i = 0; i < nused; i++) pair(used[i], n, full ? 0 : grain);      // неподвижный фон пишется один раз, ему зерно не мешает, а ступеньки убирает
           
            for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) {
                size_t i = (size_t)y * W + x; if (index_[i] == CLEAR) continue;
                const u8 *p = src + 4 * i; int q = cell(p), a = near1[q], b = near2[q], x_ = exact(p); if (x_ >= 0) { index_[i] = x_; continue; }
                if (b >= 0) { float l = 0, t = 0; for (int c = 0; c < 3; c++) { float v = pal[b][c] - pal[a][c]; l += v * v; t += v * (p[c] - pal[a][c]); } if (t / l > (bayer[y & 7][x & 7] + 0.5f) / 64) a = b; }
                index_[i] = a;
            }
            for (int i = 0; i < nused; i++) { count[used[i]] = 0; sum[used[i]][0] = sum[used[i]][1] = sum[used[i]][2] = 0; }
        }
        fwrite("\x21\xF9\x04\x05", 1, 4, out); u16_(delay); fputc(CLEAR, out); fputc(0, out);
        fputc(0x2C, out); u16_(x0); u16_(y0); u16_(x1 - x0 + 1); u16_(y1 - y0 + 1); fputc(0x87, out); fwrite(p8, 1, 768, out);
        lzw(x0, y0, x1 - x0 + 1, y1 - y0 + 1, full);
        // Холостой круг кончился: пишем целиком то, что сейчас на экране.
        if (warm && f == warm) { if (!full) { memcpy(true_, kept, N * 4); memcpy(src, shown, N * 4); out = real; full = 1; goto again; } memcpy(kept, true_, N * 4); }
       
    }
    fputc(0x3B, out); fclose(out); return 0;
}

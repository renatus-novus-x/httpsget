TARGET = httpsget.x

all: $(TARGET)

CROSS_COMPILE ?= m68k-xelf-

CC = $(CROSS_COMPILE)gcc
LD = $(CC)

CFLAGS = -Wall -O2 -g $(INC) $(DEFS) -MMD -MP
LDFLAGS = $(LIBS)
LIBS = -lsocket

AXTLS_DIR = axtls
AXTLS_INCLUDE = axtls-include

INC += -I. -I$(AXTLS_INCLUDE) -I$(AXTLS_DIR)/ssl -I$(AXTLS_DIR)/crypto -Iiconv
DEFS += -DICONV_ONLY_U2S -DCONFIG_M68K_ASM

SRCS += httpsget.c \
	iconv/iconv_mini.c

$(AXTLS_DIR)/%.o: CFLAGS += -Wno-all

SRCS += $(addprefix $(AXTLS_DIR)/, \
	ssl/asn1.c \
	ssl/loader.c \
	ssl/tls1.c \
	ssl/tls1_svr.c \
	ssl/tls1_clnt.c \
	ssl/x509.c \
	crypto/aes.c \
	crypto/bigint.c \
	crypto/crypto_misc.c \
	crypto/hmac.c \
	crypto/md5.c \
	crypto/rsa.c \
	crypto/sha1.c \
	crypto/sha256.c \
)

OBJS = $(SRCS:.c=.o)
DEPS = $(SRCS:.c=.d)

%.o: %.c
	$(CC) $(CFLAGS) -c -o $@ $<

$(TARGET): $(OBJS)
	$(LD) -o $@ $^ $(LDFLAGS)

linux unix:
	$(MAKE) CROSS_COMPILE= LIBS= DEFS=-UCONFIG_M68K_ASM

clean:
	-rm -f $(OBJS) $(DEPS) $(TARGET) $(TARGET).elf

-include $(DEPS)

.PHONY: all clean linux unix

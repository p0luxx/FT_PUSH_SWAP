# ============================================================================
#                         CONFIGURACIÓN GENERAL
# ============================================================================

NAME         = push_swap
NAME_BONUS   = checker
CC           = cc
CFLAGS       = -Wall -Wextra -Werror
INCLUDES     = -Iinclude

# ============================================================================
#                      DIRECTORIOS Y ESTRUCTURA
# ============================================================================

SRC_DIR      = src
BONUS_DIR    = bonus
LIB_DIR      = lib
BUILD_DIR    = build
OBJ_DIR      = $(BUILD_DIR)/obj

# ============================================================================
#                           FUENTES
# ============================================================================

CORE_SRCS    = push_swap.c ft_flags.c ft_bench.c

PARSING_SRCS = ft_check_argv.c ft_is_num.c ft_atol.c ft_has_duplicates.c

STACK_SRCS   = ft_init_stack.c ft_add_node.c ft_is_sorted.c \
               ft_lstnew.c ft_lstadd_back.c ft_lstadd_front.c \
               ft_lstlast.c ft_lstsize.c ft_lstdelone.c \
               ft_lstclear.c ft_lstiter.c

MOVES_SRCS   = ft_swap.c ft_push.c ft_rotate.c ft_rrotate.c \
               record_operation.c

ALGO_SRCS    = ft_sort_small.c ft_sort_simple.c \
               ft_sort_medium.c ft_sort_medium2.c ft_sort_medium3.c \
               ft_sort_complex.c ft_sort_complex2.c \
               ft_sort_adaptative.c

LIBFT_SRCS   = ft_split.c ft_strchr.c ft_strdup.c ft_strlcpy.c \
               ft_strlen.c ft_strncmp.c ft_substr.c \
               ft_memcpy.c ft_memset.c \
               ft_putchar_fd.c ft_putstr_fd.c ft_putendl_fd.c \
               ft_putnbr_fd.c ft_putunbr_fd.c ft_len_nb.c ft_len_unb.c

PRINTF_SRCS  = ft_printf.c ft_print_char.c ft_print_str.c \
               ft_print_int.c ft_print_un_int.c ft_print_hex.c \
               ft_print_ptr.c

CHECKER_SRCS = checker_bonus.c checker_utils_bonus.c

# Código compartido entre push_swap y checker
SHARED       = $(SRC_DIR)/core/ft_error.c \
               $(addprefix $(SRC_DIR)/parsing/, $(PARSING_SRCS)) \
               $(addprefix $(SRC_DIR)/stack/, $(STACK_SRCS)) \
               $(addprefix $(SRC_DIR)/moves/, $(MOVES_SRCS)) \
               $(addprefix $(LIB_DIR)/libft/, $(LIBFT_SRCS)) \
               $(addprefix $(LIB_DIR)/ft_printf/, $(PRINTF_SRCS))

SRCS         = $(addprefix $(SRC_DIR)/core/, $(CORE_SRCS)) \
               $(SRC_DIR)/parsing/ft_validate_inputs.c \
               $(addprefix $(SRC_DIR)/algorithms/, $(ALGO_SRCS)) \
               $(SHARED)

BONUS_SRCS   = $(addprefix $(BONUS_DIR)/, $(CHECKER_SRCS)) \
               $(SHARED)

# ============================================================================
#                           OBJETOS
# ============================================================================

OBJS         = $(addprefix $(OBJ_DIR)/, $(SRCS:.c=.o))
BONUS_OBJS   = $(addprefix $(OBJ_DIR)/, $(BONUS_SRCS:.c=.o))
DEPS         = $(OBJS:.o=.d) $(BONUS_OBJS:.o=.d)

# ============================================================================
#                              REGLAS
# ============================================================================

all: $(NAME)

$(NAME): $(OBJS)
	@$(CC) $(CFLAGS) $(OBJS) -o $(NAME)
	@echo "✔ $(NAME) compilado"

bonus: $(NAME_BONUS)

$(NAME_BONUS): $(BONUS_OBJS)
	@$(CC) $(CFLAGS) $(BONUS_OBJS) -o $(NAME_BONUS)
	@echo "✔ $(NAME_BONUS) compilado"

$(OBJ_DIR)/%.o: %.c Makefile
	@mkdir -p $(dir $@)
	@$(CC) $(CFLAGS) $(INCLUDES) -MMD -MP -c $< -o $@

clean:
	@rm -rf $(BUILD_DIR)

fclean: clean
	@rm -f $(NAME) $(NAME_BONUS)

re: fclean all

-include $(DEPS)

.PHONY: all bonus clean fclean re

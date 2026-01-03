MEMORY
{
  LOGGER_MSG (rw) : ORIGIN = 0x2000000, LENGTH = 128M
}

SECTIONS
{
  .logger_msg_section :
  {
    start_logger_msg_section = .;
    KEEP(*(.logger_msg))
    . = ALIGN(4);
  } > LOGGER_MSG
}
INSERT AFTER .data;
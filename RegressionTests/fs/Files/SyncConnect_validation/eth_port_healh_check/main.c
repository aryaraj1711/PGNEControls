#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/ioctl.h>
#include <errno.h>
#include <netinet/in.h>
#include <net/if.h>
#include <linux/sockios.h>
#include <linux/ethtool.h>

#define ERROR(fmt, ...) do { printf(fmt, __VA_ARGS__); return -1; } while(0)

#define ETH_LINK_STAT_ERROR     -2
#define ETH_LINK_STAT_DOWN      -1
#define ETH_LINK_STAT_UP        0

int check_interface_mii(char *ifname) {
    int soc_id = socket(AF_INET, SOCK_DGRAM, IPPROTO_IP);
    if (soc_id < 0){
        return -1;
    }
    struct ifreq ifr;
    strncpy(ifr.ifr_name, ifname, sizeof(ifr.ifr_name));
    if(ioctl(soc_id, SIOCGMIIPHY, &ifr) == -1){
        return ETH_LINK_STAT_ERROR;
    }
    ((unsigned short*) &ifr.ifr_data)[1] = 1;
    if (ioctl(soc_id, SIOCGMIIREG, &ifr) == -1){
        return ETH_LINK_STAT_ERROR;
    }
    return (((unsigned short*) &ifr.ifr_data)[3] & 0x0004) ? ETH_LINK_STAT_UP : ETH_LINK_STAT_DOWN;
}

int check_interface_ethtool(char *iface) {
    struct ifreq ifr;
    struct ethtool_value edata;
    int soc_id = socket(AF_INET, SOCK_DGRAM, IPPROTO_IP);
    if (soc_id < 0){
        return -1;
    }
    if( ! iface){
        return ETH_LINK_STAT_ERROR;
    }
    memset(&ifr, 0, sizeof(ifr));
    strncpy(ifr.ifr_name, iface, sizeof(ifr.ifr_name)-1);
    edata.cmd = ETHTOOL_GLINK;
    ifr.ifr_data = (caddr_t) &edata;
    if (ioctl(soc_id, SIOCETHTOOL, &ifr) == -1) {
        return ETH_LINK_STAT_ERROR;
    }
    return edata.data ? ETH_LINK_STAT_UP : ETH_LINK_STAT_DOWN;
}
int check_interface_iff(char* iface){
    struct ifreq ifr;
    int soc_id = socket(AF_INET, SOCK_DGRAM, IPPROTO_IP);
    if (soc_id < 0){
        return -1;
    }
    if (iface == NULL){
        return ETH_LINK_STAT_ERROR;
    }
    memset(&ifr, 0, sizeof(ifr));
    strncpy(ifr.ifr_name, iface, sizeof(ifr.ifr_name)-1);
    if (ioctl(soc_id, SIOCGIFFLAGS, &ifr) == -1) {
        return ETH_LINK_STAT_ERROR;
    }
    return ifr.ifr_flags & IFF_RUNNING ? ETH_LINK_STAT_UP : ETH_LINK_STAT_DOWN;
}

int main(int argc, char** argv) {
    //printf("%d\n", check_interface_mii("enp0s3"));
    //printf("%d\n", check_interface_ethtool("enp0s3"));
    //printf("%d\n", check_interface_iff("enp0s3"));
    if(argc < 2){
        printf("Insuffcient Arguments\n");
        return -1;
    }
    char* iface = argv[1];
    printf("MII :%d\nETH :%d\nIFF :%d\n", 
            check_interface_mii(iface),
            check_interface_ethtool(iface),
            check_interface_iff(iface));
    if(check_interface_mii(iface) == 0 ||
            check_interface_ethtool(iface) == 0 ||
            check_interface_iff(iface) == 0){
        return 0;
    }else{
        return -2;
    }
}

#include <stdio.h>
#include <curl/curl.h>
#include <string.h>
/*Source copied from
 * https://curl.haxx.se/libcurl/c/simple.html
 * This is meant to test whether it is possible for user space application to 
 * connect to remote socket
 */

/* Empty writer for curl
 */
size_t write_data(void* buffer, size_t size, size_t nmemb, void* resp){
    return size * nmemb;
}
int main(int argc, char** argv)
{
    CURL *curl;
    CURLcode res;
    char remote_server[256] = {0};
    int ret_val = 0;
    if (argc >= 2){
        if(strlen(argv[1]) > 255){
            return -1;
        }
        strncpy(remote_server, argv[1], strlen(argv[1]));
    }else{
        strncpy(remote_server, "https://example.com" , strlen("https://example.com"));
    }
    curl = curl_easy_init();
    if(curl) {
        curl_easy_setopt(curl, CURLOPT_URL, remote_server);
        curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, write_data);
        /* example.com is redirected, so we tell libcurl to follow redirection */ 
        curl_easy_setopt(curl, CURLOPT_FOLLOWLOCATION, 1L);
        /* Perform the request, res will get the return code */ 
        res = curl_easy_perform(curl);
        /* Check for errors */ 
        if(res != CURLE_OK){
            ret_val = -2;
        }else{
            ret_val = 0;
        }
        /* always cleanup */ 
        curl_easy_cleanup(curl);
    }
    return ret_val;
}

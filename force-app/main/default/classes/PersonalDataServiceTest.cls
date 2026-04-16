/**
 * Created by jevgenisa on 01.10.2021.
 */

@IsTest
public class PersonalDataServiceTest {
    class PersonalDataServiceMock extends PersonalDataService{
        protected override HttpResponse sendTokenRequest(HttpRequest request){
            HttpResponse r= new HttpResponse();
            r.setStatusCode(200);
            AccessTokenResponseDto responseDto= new AccessTokenResponseDto();
            responseDto.token='token';
            r.setBody(JSON.serialize(responseDto));
            return r;
        }
    }

    @IsTest
    static void getAccessTokenShouldReturnToken(){
        System.assertEquals('token',new PersonalDataServiceMock().getAccessToken());
    }

}